#include "postprocess.h"

#include <algorithm>
#include <cmath>

#include "fa/core/log.h"

#include "post_palette.h"
#include "postprocess_resolve.h"
#include "render_features.h"
#include "gpu/sokol_shaders.h"
#include "shaders/exposure.glsl.h"
#include "shaders/post.glsl.h"

namespace fa::render {

namespace {

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

template <class T>
void apply_uniforms(gpu::CommandList& list, int slot, const T& u) {
    list.set_uniforms(slot, gpu::Range{&u, sizeof(T)});
}

constexpr float kMaxEv = 16.0f;      // +-16 stops: far beyond anything a display or a float target keeps
constexpr int kLumaSize = 32;        // the exposure measures the frame at 32x32 (exposure.glsl)
constexpr float kMaxSpeed = 100.0f;  // per second: 100 is "at once" at 60 fps

}  // namespace

BloomSettings bloom_from_stack(const PostStack& stack) {
    if (!stack.has(PostEffect::Bloom)) return {};
    const PostProcess& f = stack.fx;
    BloomSettings b = sanitize_bloom(true, f.bloomThreshold, f.bloomIntensity, f.bloomRadius, f.bloomScreenSpace);
    b.threshold =
        std::clamp(finite_or(f.bloomThreshold, b.threshold), 0.0f, 20.0f);  // above 1: HDR light of a linear scene
    b.knee = std::clamp(finite_or(f.bloomKnee, 0.0f), 0.0f, 1.0f);
    b.dirtIntensity = std::clamp(finite_or(f.bloomLensDirtIntensity, 1.0f), 0.0f, 10.0f);
    b.dirt = f.bloomLensDirt;
    return b;
}

PostPlan make_post_plan(const CameraInfo& cam, bool linear, std::uint32_t forceEffects, std::uint64_t frame,
                        float designScale, const CameraInfo* frameCam) {
    PostPlan p;
    const CameraInfo& fc = frameCam ? *frameCam : cam;
    p.bloom = fc.bloom;
    p.colorFilter = std::clamp(fc.colorFilter, 0, 5);
    p.screenFilter = std::clamp(fc.screenFilter, 0, 5);
    p.sceneLinear = linear;
    std::uint32_t read = forceEffects;
    if (cam.postStack) {
        std::uint32_t drawn = cam.postStack->mask & post_drawn_mask();  // an effect that is not drawn reads nothing
        // The depth of field in tiltShift mode blurs by the screen position: it reads no depth (it also runs on a 2D scene and on a
        // frame with no 3D mesh).
        if (post_dof_tilt(*cam.postStack)) drawn &= ~(1u << int(PostEffect::DepthOfField));
        // The outline reads the prepass in depth mode only, and only when it has a width and an opacity (post_fx.h).
        const std::uint32_t outlineBit = 1u << int(PostEffect::Outline);
        if ((drawn & outlineBit) != 0 && !make_post_fx(*cam.postStack, frame, designScale).outline_depth())
            drawn &= ~outlineBit;
        // The ambient occlusion draws when it has an intensity and a radius (renderer_ssao.h); without, it reads nothing.
        const std::uint32_t ssaoBit = 1u << int(PostEffect::Ssao);
        if ((drawn & ssaoBit) != 0) {
            p.ssao = ssao_from_stack(*cam.postStack);
            if (!p.ssao.enabled) drawn &= ~ssaoBit;
        }
        // The bounced light likewise (renderer_ssgi.h). It also reads the albedo and the metalness, and the motion of what it accumulates.
        const std::uint32_t ssgiBit = 1u << int(PostEffect::Ssgi);
        if ((drawn & ssgiBit) != 0) {
            p.ssgi = ssgi_from_stack(*cam.postStack);
            if (p.ssgi.enabled) {
                p.request_gbuffer();
                p.request_velocity();
            } else {
                drawn &= ~ssgiBit;
            }
        }
        // The reflections read the prepass only with an intensity above 0 (renderer_ssr.h).
        if ((drawn & (1u << int(PostEffect::Ssr))) != 0 && !ssr_active(*cam.postStack))
            drawn &= ~(1u << int(PostEffect::Ssr));
        // Fog and sun shafts read the depth only when they have something to draw (a fog with no density, shafts with no intensity do not).
        if ((drawn & (1u << int(PostEffect::Fog))) != 0 && !fog_has_effect(*cam.postStack))
            drawn &= ~(1u << int(PostEffect::Fog));
        if ((drawn & (1u << int(PostEffect::SunShafts))) != 0 && !shafts_has_effect(*cam.postStack))
            drawn &= ~(1u << int(PostEffect::SunShafts));
        // The underwater view is drawn by the engine whenever a camera is in a Water, not by the stack's switch (which only tunes the wobble):
        // the bit alone reads nothing. plan_job asks for the prepass of a camera that is in the water.
        drawn &= ~(1u << int(PostEffect::Underwater));
        read |= drawn;
        // The per-object motion blur reads the velocity image (every other effect asks through post_effect_needs_velocity, which cannot see
        // a setting). It asks on the frames that do not blur yet too (the first, a cut): the history of the objects' models is only kept for
        // a frame that asked, so the next frame blurs the objects' own motion and not only the camera's.
        if ((drawn & (1u << int(PostEffect::MotionBlur))) != 0 &&
            cam.postStack->fx.motionBlurMode == MotionBlurMode::Object && cam.postStack->fx.motionBlurIntensity > 0.0f)
            p.request_velocity();
    }
    p.readMask = read;
    p.needsDepth = post_mask_needs_depth(read);
    p.needsNormals = post_mask_needs_normals(read);
    if (post_mask_needs_velocity(read)) {
        // not request_velocity(): only the effects ask here, and a frame that does not draw them takes it back
        p.needsVelocity = true;
        p.request_reactive();  // only the temporal antialiasing reads the velocity here, and it reads the mask too
    }
    if (!cam.postStack) {
        // No stack: only what the bloom and the colour filter above say (both off then), and the transient screen effects of the camera
        // (a flash or a fade of a game that has no PostProcess).
        if (!cam.screenFx.empty()) {
            add_screen_fx(p.fx, cam.screenFx, cam.queryViewProj);
            p.linear = linear && (p.colorFilter != 0 || p.fx.any());
        }
        return p;
    }
    const PostStack& s = *cam.postStack;
    const PostProcess& f = s.fx;
    if (s.has(PostEffect::Exposure)) {
        p.exposure = true;
        p.autoExposure = f.exposureMode == ExposureMode::Auto;
        p.exposureEv = std::clamp(finite_or(f.exposureEv, 0.0f), -kMaxEv, kMaxEv);
        float lo = std::clamp(finite_or(f.exposureMinEv, -4.0f), -kMaxEv, kMaxEv);
        float hi = std::clamp(finite_or(f.exposureMaxEv, 4.0f), -kMaxEv, kMaxEv);
        if (lo > hi) std::swap(lo, hi);
        p.minEv = lo;
        p.maxEv = hi;
        p.adaptationSpeed = std::clamp(finite_or(f.exposureAdaptationSpeed, 2.0f), 0.0f, kMaxSpeed);
    }
    if (s.has(PostEffect::Tonemap)) {
        p.tonemap = true;
        p.tonemapMode = std::clamp(int(f.tonemapMode), 0, 4);
    }
    p.fx = make_post_fx(s, frame, designScale);
    if (!cam.screenFx.empty()) add_screen_fx(p.fx, cam.screenFx, cam.queryViewProj);
    p.lut = p.fx.lut ? f.colorGradingLut : std::string();
    if (p.fx.palette) p.palette = f.palette.empty() ? std::string(kDefaultPalette) : f.palette;
    // A linear scene is converted (and encoded) by the final pass only when something needs it; otherwise the present copy encodes it.
    p.linear = linear && (p.exposure || p.tonemap || p.colorFilter != 0 || p.fx.any());
    return p;
}

PostRectUv post_rect_uv(const PostRect& rect, int picW, int picH) {
    PostRectUv uv;
    if (picW <= 0 || picH <= 0 || rect.whole(picW, picH)) return uv;
    uv.x = float(rect.x) / float(picW);
    uv.y = float(rect.y) / float(picH);
    uv.w = float(rect.w) / float(picW);
    uv.h = float(rect.h) / float(picH);
    return uv;
}

PostRectUv post_rect_uv_native(const PostRect& rect, int picW, int picH, bool gl) {
    PostRectUv uv = post_rect_uv(rect, picW, picH);
    if (gl) uv.y = 1.0f - (uv.y + uv.h);  // the render targets of OpenGL have their origin at the bottom
    return uv;
}

Vec2 post_source_uv(Vec2 s, const PostRect& rect, int picW, int picH, bool gl, int w, int h) {
    auto flip = [gl](Vec2 v) { return Vec2{v.x, gl ? 1.0f - v.y : v.y}; };  // post.glsl flip_v
    if (picW <= 0 || picH <= 0 || rect.whole(picW, picH)) return flip(s);
    const PostRectUv uv = post_rect_uv(rect, picW, picH);
    const float hx = 0.5f / float(std::max(w, 1)), hy = 0.5f / float(std::max(h, 1));
    const float cx = std::clamp(s.x, hx, 1.0f - hx), cy = std::clamp(s.y, hy, 1.0f - hy);
    return flip(Vec2{cx * uv.w + uv.x, cy * uv.h + uv.y});
}

namespace {

// Bit 2048 of the effect mask (post.glsl): the pass covers one camera's rectangle of the picture.
constexpr int kFxRect = 2048;

// The effects' uniforms (post.glsl, post_fx_params): the plan's PostFx laid out as the shader reads it. `w` x `h`: the size of the pass's
// own area (the camera's rectangle, or the whole picture); `picW` x `picH` the picture's, `rect` the camera's rectangle in it (`partial`).
post_post_fx_params_t fx_uniforms(const PostFx& fx, const LutInfo& lut, const PaletteInfo& palette, bool gl, int w,
                                  int h, bool partial, const PostRect& rect, int picW, int picH) {
    post_post_fx_params_t u{};
    const int mask = fx.mask() | (partial ? kFxRect : 0);
    u.ex[0] = float(mask);
    u.ex[1] = gl ? 1.0f : 0.0f;
    u.ex[2] = float(w) / float(std::max(h, 1));
    u.ex[3] = float(fx.grainSeed);
    u.ln[0] = fx.lensK;
    u.ln[1] = fx.lensZoom;
    u.ln[2] = fx.lensCenter.x;
    u.ln[3] = fx.lensCenter.y;
    u.ab[0] = fx.aberrationAmount;
    u.ab[1] = fx.sharpenWeight;
    u.ab[2] = fx.lutContribution;
    u.ab[3] = fx.contrast;
    auto set = [](float* dst, Vec3 v, float w4) {
        dst[0] = v.x;
        dst[1] = v.y;
        dst[2] = v.z;
        dst[3] = w4;
    };
    set(u.wb, fx.whiteBalance, fx.saturation);
    set(u.lf, fx.lift, fx.hueA);
    set(u.gn, fx.gain, fx.hueB);
    set(u.ig, fx.invGamma, fx.hueC);
    u.vg[0] = fx.vignetteIntensity;
    u.vg[1] = fx.vignetteSmoothness;
    u.vg[2] = fx.vignetteRoundness;
    u.vg[3] = fx.grainIntensity * kGrainStrength;
    u.vc[0] = fx.vignetteCenter.x;
    u.vc[1] = fx.vignetteCenter.y;
    u.vc[2] = fx.grainSize;
    u.vc[3] = fx.grainResponse;
    set(u.vk, fx.vignetteColor, 0.0f);
    u.lt[0] = float(lut.size);
    u.lt[1] = float(lut.cols);
    u.lt[2] = float(lut.rows);
    u.ol[0] = fx.outlineWidth;
    u.ol[1] = fx.outlineDepthThreshold;
    u.ol[2] = fx.outlineNormalThreshold;
    u.ol[3] = fx.outlineAlphaThreshold;
    set(u.oc, fx.outlineColor, fx.outlineOpacity);
    u.ap[0] = float(fx.pixelateBlock);
    u.ap[1] = float(fx.posterizeLevels);
    u.ap[2] = float(w);  // the outline's image has the size of the camera's rectangle
    u.ap[3] = float(h);
    // The camera-local screen uv to the outline image's uv: the identity, the image has the size of the camera's rectangle (the
    // prepass and the coverage image are drawn at that size, and the pass is in camera-local coordinates).
    u.ax[0] = 1.0f;
    u.ax[1] = 1.0f;
    const PostRectUv uv = post_rect_uv(partial ? rect : PostRect{}, picW, picH);
    // The transient screen effects (post.glsl sw, hz, rb, ov); the arrays hold two vec4 per ring / haze, unused ones stay 0.
    for (int i = 0; i < fx.ringCount; ++i) {
        const ShockRing& r = fx.rings[std::size_t(i)];
        float* g = u.sw[2 * i];
        g[0] = r.center.x;
        g[1] = r.center.y;
        g[2] = r.radius;
        g[3] = r.halfWidth;
        u.sw[2 * i + 1][0] = r.push;
    }
    for (int i = 0; i < fx.hazeCount; ++i) {
        const HazeBand& band = fx.hazes[std::size_t(i)];
        for (int k = 0; k < 4; ++k) u.hz[2 * i][k] = band.region[std::size_t(k)];
        u.hz[2 * i + 1][0] = band.strength;
        u.hz[2 * i + 1][1] = band.frequency;
        u.hz[2 * i + 1][2] = band.phase;
    }
    if (fx.radialBlur) {
        u.rb[0] = fx.radialCenter.x;
        u.rb[1] = fx.radialCenter.y;
        u.rb[2] = fx.radialLength;
        u.rb[3] = float(fx.radialSamples);
    }
    if (fx.overlay) set(u.ov, fx.overlayColor, fx.overlayAlpha);
    if (fx.palette) {
        u.pl[0] = float(palette.size);
        u.pl[1] = float(palette.cols);
        u.pl[2] = fx.palette_dithered() ? float(palette.ditherSize) : 0.0f;
        u.pl[3] = float(fx.paletteCell);
        u.pm[0] = palette_dither_amplitude(fx.paletteStrength, std::size_t(palette.colors));
    }
    u.rc[0] = uv.x;  // top-left uv: the shader's flip_v is applied after it (src_uv)
    u.rc[1] = uv.y;
    u.rc[2] = uv.w;
    u.rc[3] = uv.h;
    return u;
}

}  // namespace

namespace {

// The effects a piece of the final pass runs (PostSlice): the ones of its stages. The pixelate is in every piece (it
// moves the position they all read).
PostFx sliced_fx(const PostFx& in, const PostSlice& s) {
    PostFx fx = in;
    if (!s.has(kStageScene)) {
        fx.lens = fx.aberration = fx.radialBlur = false;
        fx.ringCount = fx.hazeCount = 0;
    }
    if (!s.has(kStageGrade)) fx.grade = fx.lut = false;
    if (!s.has(kStageVignette)) fx.vignette = false;
    if (!s.has(kStageSharpen)) fx.sharpen = false;
    if (!s.has(kStageOutline)) fx.outline = false;
    if (!s.has(kStagePosterize)) fx.posterize = false;
    if (!s.has(kStageGrain)) fx.grain = false;
    if (!s.has(kStageTail)) fx.overlay = fx.palette = false;
    return fx;
}

}  // namespace

void run_post_pass(Gpu& gpu, const PostPlan& plan, bool finalPass, int filter, bool autoExposure, const PassDesc& pass,
                   gpu::View src, gpu::View expo, gpu::View white, gpu::View aux, int picW, int picH,
                   const OutputTarget& output, const PostRect& rect, const PostSlice& slice) {
    const bool partial = !rect.whole(picW, picH);
    const int w =
        partial ? rect.w
                : picW;  // the pass's own area: the camera's rectangle (its pixels are the ones the effects count)
    const int h = partial ? rect.h : picH;
    // finalPass: the pass that converts and draws the effects; the colour-filter-only pass has neither. A piece of it
    // (`slice`) runs only the stages it holds; the conversion is the first stage's and the colour filter the tail's.
    const bool convertAll = finalPass && plan.convert();
    const bool convert = convertAll && slice.has(kStageScene);
    PostFx all = finalPass ? plan.fx : PostFx{};
    all.lut = all.lut && plan.lutInfo.view.id != 0;  // the table the renderer found (none: the effect is skipped)
    all.palette = all.palette && plan.paletteInfo.lut.id != 0;  // the same for the palette's table
    if (slice.whole()) all.outline = all.outline && aux.id != 0;
    PostFx fx = sliced_fx(all, slice);
    const bool lut = fx.lut;
    const bool palette = fx.palette;
    const bool dither = fx.palette_dithered() && plan.paletteInfo.dither.id != 0;
    if (palette && !dither) fx.paletteDither = 0;  // a matrix that could not be made: the nearest colour only
    fx.outline = fx.outline && aux.id != 0;        // the image the outline reads was not made: no outline
    gpu::CommandList& list = gpu.commands();
    list.begin_pass(pass);
    list.set_pipeline(gpu.post_pipeline(pass.format));
    if (partial) {  // the triangle covers the rectangle only: uv runs 0..1 across it
        list.set_viewport(rect.x, rect.y, rect.w, rect.h, true);
        list.set_scissor(rect.x, rect.y, rect.w, rect.h, true);
    }
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_post_tex] = src;
    b.views[VIEW_post_expo_tex] = expo;
    b.views[VIEW_post_lut_tex] = lut ? plan.lutInfo.view : white;
    b.views[VIEW_post_aux_tex] = fx.outline ? aux : white;
    b.views[VIEW_post_pal_tex] = palette ? plan.paletteInfo.lut : white;
    b.views[VIEW_post_dither_tex] = dither ? plan.paletteInfo.dither : white;
    b.samplers[SMP_post_aux_smp] = gpu.sampler(SamplerKind::Nearest);
    b.samplers[SMP_post_smp] =
        gpu.sampler(SamplerKind::Nearest);  // the source has the size of the destination: texel for texel
    b.samplers[SMP_post_lin_smp] = gpu.sampler(SamplerKind::LinearClamp);  // the lens and the LUT
    list.set_bindings(b);
    post_post_vs_params_t vu{};
    vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
    apply_uniforms(list, UB_post_post_vs_params, vu);
    post_post_params_t u{};
    u.p[0] = plan.linear ? 1.0f : 0.0f;
    u.p[1] = convert ? 1.0f : 0.0f;
    // The HDR tonemap only for a picture that stays as it is: a colour filter works on what an SDR screen shows (and clamps).
    const bool hdr = convert && filter == 0 && output.extended();
    u.p[2] = hdr ? 1.0f : 0.0f;
    u.p[3] = slice.tail() ? float(filter) : 0.0f;
    u.q[0] = convert && plan.tonemap ? float(plan.tonemapMode) : 0.0f;
    u.q[1] = convert && plan.exposure ? std::exp2(plan.exposureEv) : 1.0f;
    u.q[2] = convert && plan.exposure && autoExposure ? 1.0f : 0.0f;
    // The dither: one 8-bit step of the display. Not under a posterize or a palette: it would move a colour across a level, or off the
    // palette's colours.
    u.q[3] = slice.tail() && (convertAll || all.any()) && !all.posterize && !all.palette ? 1.0f / 255.0f : 0.0f;
    u.r[0] = float(w);
    u.r[1] = float(h);
    if (hdr) {
        const int mode = plan.tonemap ? plan.tonemapMode : 0;
        const HdrShoulder sh = hdr_shoulder(mode);
        u.h[0] = output.headroom;
        u.h[1] = sh.input;
        u.h[2] = sh.slope;
        u.h[3] = sh.start;
    }
    apply_uniforms(list, UB_post_post_params, u);
    apply_uniforms(list, UB_post_post_fx_params,
                   fx_uniforms(fx, plan.lutInfo, plan.paletteInfo, gpu.is_gl(), w, h, partial, rect, picW, picH));
    list.draw(0, 3, 1);
    list.end_pass();
}

// ---- automatic exposure ------------------------------------------------------------------------------------------------------

void AutoExposure::warn_luma_missing() {
    if (warnedLuma_) return;
    warnedLuma_ = true;
    FA_WARN(
        "render",
        "PostProcess.exposureMode auto: the 32x32 measuring target could not be made this frame (the GPU is short of "
        "memory?); the exposure stays where it was and the measure continues when it can. Hint: set exposureMode to "
        "manual if it keeps happening.");
}

bool AutoExposure::ensure_targets(Gpu& gpu) {
    gpu::Device& device = gpu.device();
    if (ev_[0].valid(device) && ev_[1].valid(device)) return true;
    for (Target& t : ev_) destroy_target(device, t);
    device_ = &device;
    TargetDesc d;
    d.label = "exposure-ev";
    d.width = d.height = 1;
    // RGBA16F on every GPU, the EV as the sum of two channels (exposure.glsl): a plain 16-bit EV stalls once prev + (target - prev) * k
    // is under half a step of it (0.14 EV short at speed 0.5 and 144 frames a second, for an EV between 1 and 2), so the adaptation
    // would depend on the frame rate; a 32-bit target is not filterable or renderable everywhere (WebGL2, iOS).
    d.colorFormat = gpu::PixelFormat::Rgba16F;
    for (Target& t : ev_) t = make_target(device, d);
    if (!ev_[0].valid(device) || !ev_[1].valid(device)) {
        for (Target& t : ev_) destroy_target(device, t);
        if (!warned_) {
            warned_ = true;
            FA_ERROR("render",
                     "PostProcess.exposureMode auto: cannot create the 1x1 exposure target; the exposure "
                     "stays at exposureEv (it tries again in {} frames). "
                     "Hint: set exposureMode to manual.",
                     kRetryFrames);
        }
        return false;
    }
    fresh_ = true;
    return true;
}

void AutoExposure::release() {
    if (device_) {  // nothing was made before ensure_targets
        for (Target& t : ev_) destroy_target(*device_, t);
    }
    fresh_ = true;
    retryAt_ = 0;
    lumaChecked_ = false;
    declaredBefore_ = false;
    cur_ = 0;
    device_ = nullptr;
}

#if defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4324)  // the closures hold alignas(16) uniform blocks
#endif
ResourceId AutoExposure::add_passes(FrameGraph& graph, TransientTargets& targets, Gpu& gpu, const PostPlan& plan,
                                    ResourceId game, gpu::View srcTex, float dt, std::uint64_t serial, int* drawCalls,
                                    const std::string& job, int picW, int picH) {
    if (!plan.exposure || !plan.autoExposure) return {};
    const gpu::PixelFormat fmt = gpu.scene_format();
    if (fmt != gpu::PixelFormat::Rgba16F) {
        if (!warned_) {
            warned_ = true;
            FA_WARN("render",
                    "PostProcess.exposureMode auto needs a float render target and this GPU draws the game in {}: the "
                    "exposure "
                    "stays at exposureEv. Hint: set exposureMode to manual",
                    fmt == gpu::PixelFormat::Rgba8 ? "RGBA8" : "a format without it");
        }
        return {};
    }
    // A failed attempt (a GPU out of memory) leaves the exposure manual for kRetryFrames frames and then tries again, so a spike of
    // memory use is not for ever. The count is of frames that ask for this exposure, never of time.
    if (serial < retryAt_) return {};
    if (!gpu.exposure_ready() || !ensure_targets(gpu)) {
        retryAt_ = serial + kRetryFrames;
        return {};
    }
    // The 32x32 level of the measure: tried once (until release()), so that a GPU that cannot is one warning and the exposure stays
    // manual; the pool keeps the target for the frames after it, the graph asks for it again.
    TransientDesc ld;
    ld.width = ld.height = kLumaSize;
    ld.format = TargetFormat{fmt, gpu::PixelFormat::None, 1};
    ld.label = job.empty() ? std::string("exposure-luma") : job + "/exposure-luma";  // unique in the graph
    if (!lumaChecked_) {
        const std::uint64_t h = targets.pool.acquire(ld);
        if (h == 0) {
            retryAt_ = serial + kRetryFrames;
            if (!warned_) {
                warned_ = true;
                FA_ERROR(
                    "render",
                    "PostProcess.exposureMode auto: cannot create the 32x32 measuring target; the exposure stays at "
                    "exposureEv (it tries again in {} frames). Hint: set exposureMode to manual.",
                    kRetryFrames);
            }
            return {};
        }
        targets.pool.release(h);
        lumaChecked_ = true;
    }

    // First frame, new targets or a gap (the exposure was off for a frame): take the measured value at once.
    const bool reset = fresh_ || !declaredBefore_ || lastSerial_ + 1 != serial;
    fresh_ = false;
    declaredBefore_ = true;
    lastSerial_ = serial;

    const int prev = cur_, next = 1 - cur_;
    const ResourceId prevRes = graph.import_target(job + "/exposure-ev-" + std::to_string(prev), ev_[prev].color.id,
                                                   TransientDesc{1, 1, ev_[prev].format, "exposure-ev"});
    const ResourceId nextRes = graph.import_target(job + "/exposure-ev-" + std::to_string(next), ev_[next].color.id,
                                                   TransientDesc{1, 1, ev_[next].format, "exposure-ev"});
    const ResourceId luma = graph.create_transient(ld);
    TransientTargets* tt = &targets;
    Gpu* g = &gpu;
    AutoExposure* self = this;
    const std::string prefix = job.empty() ? std::string() : job + "/";

    {
        GraphPass p;
        p.name = prefix + "exposure-luma";
        p.reads = {game};
        p.writes = {luma};
        exposure_exposure_luma_params_t u{};
        u.p[0] = plan.linear ? 1.0f : 0.0f;
        // The measured part of the picture: a camera's rectangle (its own picture; the others' pixels never count), in this
        // backend's uv. Without a rectangle (or without the picture's size) all of it.
        const PostRectUv ruv = post_rect_uv_native(plan.rect, picW, picH, gpu.is_gl());
        const float rx = ruv.x, ry = ruv.y, rw = ruv.w, rh = ruv.h;
        u.p[1] = rw / float(kLumaSize);
        u.p[2] = rh / float(kLumaSize);
        u.rc[0] = rx;
        u.rc[1] = ry;
        u.rc[2] = rw;
        u.rc[3] = rh;
        p.execute = [=](const PassContext& c) {
            const Target* t = tt->get(c.handle(luma));
            if (!t) {
                self->warn_luma_missing();
                return;
            }
            PassDesc pd = pass_into(*t, "exposure-luma");
            pd.colorLoad = gpu::LoadAction::DontCare;  // every texel is drawn
            gpu::CommandList& list = c.commands() ? *c.commands() : g->commands();
            list.begin_pass(pd);
            list.set_pipeline(g->exposure_pipeline(ExposureStage::Luma, pd.format));
            gpu::Bindings b;
            b.vertexBuffers[0] = g->fullscreen_triangle();
            b.views[VIEW_exposure_tex] = srcTex;
            b.samplers[SMP_exposure_smp] = g->sampler(SamplerKind::LinearClamp);
            list.set_bindings(b);
            exposure_exposure_vs_params_t vu{};
            vu.flip[0] = g->is_gl() ? 1.0f : 0.0f;
            apply_uniforms(list, UB_exposure_exposure_vs_params, vu);
            apply_uniforms(list, UB_exposure_exposure_luma_params, u);
            list.draw(0, 3, 1);
            list.end_pass();
            ++*drawCalls;
        };
        graph.add_pass(std::move(p));
    }
    {
        GraphPass p;
        p.name = prefix + "exposure-adapt";
        p.reads = {luma, prevRes};
        p.writes = {nextRes};
        exposure_exposure_adapt_params_t u{};
        u.p[0] = std::clamp(finite_or(dt, 0.0f), 0.0f, 1.0f);
        u.p[1] = plan.adaptationSpeed;
        u.p[2] = plan.minEv;
        u.p[3] = plan.maxEv;
        u.q[0] = reset ? 1.0f : 0.0f;
        p.execute = [=](const PassContext& c) {
            const Target* lt = tt->get(c.handle(luma));
            if (!lt) {
                self->warn_luma_missing();
                return;
            }
            Target& dst = self->ev_[next];
            PassDesc pd = pass_into(dst, "exposure-adapt");
            pd.colorLoad = gpu::LoadAction::DontCare;
            gpu::CommandList& list = c.commands() ? *c.commands() : g->commands();
            list.begin_pass(pd);
            list.set_pipeline(g->exposure_pipeline(ExposureStage::Adapt, pd.format));
            gpu::Bindings b;
            b.vertexBuffers[0] = g->fullscreen_triangle();
            b.views[VIEW_exposure_luma_tex] = lt->texView;
            b.views[VIEW_exposure_prev_tex] = self->ev_[prev].texView;
            b.samplers[SMP_exposure_smp] = g->sampler(SamplerKind::LinearClamp);
            list.set_bindings(b);
            exposure_exposure_vs_params_t vu{};
            vu.flip[0] = g->is_gl() ? 1.0f : 0.0f;
            apply_uniforms(list, UB_exposure_exposure_vs_params, vu);
            apply_uniforms(list, UB_exposure_exposure_adapt_params, u);
            list.draw(0, 3, 1);
            list.end_pass();
            ++*drawCalls;
            self->cur_ = next;  // the next frame reads what this one wrote
        };
        graph.add_pass(std::move(p));
    }
    return nextRes;
}
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

}  // namespace fa::render
