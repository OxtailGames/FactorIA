// Renderer::Impl, part 2: the game target, the CameraView and Camera.renderTarget images, the 2D light buffer and
// shadow targets, the colour filter and the RGBA8 readback. The Target helpers are in target.cpp.
#include "renderer_impl.h"

#include <algorithm>

namespace fa {

render::LowResSize Renderer::Impl::low_size() const {
    return render::low_res_size(lowRes, targetW, targetH, scaleMode == ScaleMode::Expand);
}

// Where the finished image lands in a window of fbW x fbH. The low-resolution picture sent straight to the window is placed by its own scaling
// rule (render.lowRes.scaling, the pixel aspect); every other image is the design size (the render scale only changes how many texels it has,
// and a display screen's image has a whole multiple of them) and is placed by the display's scale mode.
Viewport Renderer::Impl::image_viewport(ScaleMode mode, int fbW, int fbH) const {
    if (low_direct() && fbW > 0 && fbH > 0 && physW > 0 && physH > 0) {
        const render::LowResPlacement p =
            render::low_res_placement(lowRes.scaling, physW, physH, lowRes.pixelAspect, fbW, fbH);
        if (p.w > 0 && p.h > 0) return {float(p.x), float(p.y), float(p.w), float(p.h), p.scaleY};
    }
    return compute_viewport(mode, fbW, fbH, targetW, targetH);
}

// Where the finished picture itself lands in the window: the pointer mapping uses this, so a click lands where the picture shows it. It is the
// image of image_viewport, except that a display screen that placed the low-resolution picture inside its image (bars around it) maps the
// design size onto the picture, as it does when the picture goes to the window itself. The bend of a CRT's tube is not part of it.
Viewport Renderer::Impl::present_viewport(ScaleMode mode, int fbW, int fbH) const {
    const Viewport vp = image_viewport(mode, fbW, fbH);
    if (!screenActive || !lowActive || physW <= 0 || physH <= 0) return vp;
    const std::array<float, 4>& r = screenLayout.rect;
    if (r[2] <= 0.0f || r[3] <= 0.0f || (r[2] >= 1.0f && r[3] >= 1.0f)) return vp;
    const float w = vp.w * r[2], h = vp.h * r[3];
    return {vp.x + vp.w * r[0], vp.y + vp.h * r[1], w, h, h / float(physH)};
}

// The rectangle of the design image the low-resolution picture fills when the upscale stage places it there (hud "native", stretch_upscale: the
// same arguments). A screen (render.screen) places it in its own image and present_viewport maps the pointer onto the picture, so nothing here.
bool Renderer::Impl::low_view_placement(render::LowResPlacement& place) const {
    if (!lowActive || !upscaleStage || !low_staged() || screenLive || physW <= 0 || physH <= 0) return false;
    place = render::low_res_placement(lowRes.scaling, physW, physH, lowRes.pixelAspect, targetW, targetH);
    if (place.w <= 0 || place.h <= 0) return false;
    return place.x != 0 || place.y != 0 || place.w != targetW || place.h != targetH;
}

Vec2 Renderer::Impl::pointer_to_view(Vec2 d) const {
    render::LowResPlacement p;
    if (!low_view_placement(p)) return d;
    return {(d.x - float(p.x)) * float(targetW) / float(p.w), (d.y - float(p.y)) * float(targetH) / float(p.h)};
}

Vec2 Renderer::Impl::view_to_pointer(Vec2 v) const {
    render::LowResPlacement p;
    if (!low_view_placement(p)) return v;
    return {float(p.x) + v.x * float(p.w) / float(targetW), float(p.y) + v.y * float(p.h) / float(targetH)};
}

bool Renderer::Impl::over_low_picture(Vec2 d) const {
    render::LowResPlacement p;
    if (!low_view_placement(p)) return true;
    return d.x >= float(p.x) && d.y >= float(p.y) && d.x < float(p.x + p.w) && d.y < float(p.y + p.h);
}

void Renderer::Impl::create_targets(int w, int h, bool settle) {
    ++targetBuilds;
    destroy_targets();
    targetW = std::max(1, w);
    targetH = std::max(1, h);
    if (stereoView) {
        // Two eyes: the images are one eye's. targetW / targetH stay the window's (renderer_stereo.cpp).
        renderScale = requestedScale;
        renderBaseScale = requestedBase;
        physW = std::max(1, int(std::lround(double(stereoView->width) * renderScale)));
        physH = std::max(1, int(std::lround(double(stereoView->height) * renderScale)));
    } else if (lowActive) {
        // An absolute size: the render scale is what it amounts to at the design size (the glyphs and the CameraViews follow it), the player's
        // scale and the dynamic resolution are not read.
        const render::LowResSize s = low_size();
        physW = std::max(1, s.w);
        physH = std::max(1, s.h);
        renderScale = renderBaseScale = std::min(float(physW) / float(targetW), float(physH) / float(targetH));
    } else {
        renderScale = requestedScale;
        renderBaseScale = requestedBase;
        physW = std::max(1, int(std::lround(double(targetW) * renderScale)));
        physH = std::max(1, int(std::lround(double(targetH) * renderScale)));
    }
    make_game_targets();
    // A GPU can list a float format as renderable and still refuse these images: GLES3/WebGL2 with multisampling but without
    // EXT_color_buffer_float, a framebuffer the driver calls incomplete (sokol marks the image or the attachment view
    // FAILED). Then the game is drawn in the next format of the chain (Gpu::init: R11G11B10 or SRGB8A8 in a linear scene, then
    // RGBA8, where everything clamps at white and hdr_scene() says false) rather than not at all. The same check runs on every
    // backend (GL, GLES, D3D11, Metal). FA_SCENE_FORMAT=rgba16f_invalid is a test hook: it makes the check fail on a GPU that
    // never would, to run the fall-back there.
    // Only the FIRST creation in a colour space may change the format (`settle`: the colour space has just been switched), and
    // only when the same size works in the next one: later calls (an Expand-mode resize, a render scale for a big screenshot) can
    // fail for a moment (out of GPU memory), and that must not downgrade the game for good in the middle of it. Then the old
    // behaviour stays: the failure is reported by the capture or the frame that needs the target.
    if (initialized && !settle) return;
    const char* hook = std::getenv("FA_SCENE_FORMAT");
    const bool hookInvalid = hook && std::string(hook) == "rgba16f_invalid";
    auto refused = [&] {
        return !game_targets_valid() || (hookInvalid && gpu.scene_format() == gpu::PixelFormat::Rgba16F);
    };
    if (!refused() || gpu.scene_format() == gpu::PixelFormat::Rgba8) return;
    scaleStepOnly = false;  // another scene format: every image is made again
    const int first = gpu.scene_pick();
    const gpu::PixelFormat firstFormat = gpu.scene_format();
    while (gpu.next_scene_format()) {
        destroy_targets();
        make_game_targets();
        if (refused()) continue;
        FA_WARN("render", "The GPU cannot make the {}x{} game target in {}{}, but can in {}: the game is drawn in {}{}",
                physW, physH, pixel_format_name(firstFormat), game_samples() > 1 ? " with multisampling" : "",
                pixel_format_name(gpu.scene_format()), pixel_format_name(gpu.scene_format()),
                gpu.scene_is_float()
                    ? ""
                    : " (colours above white are clamped, PostProcess bloom is weaker, hdr_scene() is false)");
        return;
    }
    // Nothing of the chain works: it is not the format; keep the first one and its errors.
    destroy_targets();
    gpu.set_scene_pick(first);
    make_game_targets();
}

// SceneSettings.colorSpace of the world about to be drawn, and whether the eyes see the real world (their picture needs an
// alpha): a change of the scene's format (RGBA8 <-> SRGB8A8; RGBA16F stays) makes the game target again; the textures, the pipelines and every other resource are kept (the shaders fix the textures that
// were made for the other colour space, TextureAsset::tex_fix).
void Renderer::Impl::sync_color_space(const World& world) {
    const bool linear = world.settings().colorSpace == ColorSpace::Linear;
    const bool alphaChanged = gpu.set_need_alpha(see_through());
    bool formatChanged = false;
    if (linear != gpu.linear()) {
        if (!linear)
            destroy_target(gpu.device(), editorTarget);  // back in gamma the viewport shows the game image itself
        formatChanged = gpu.set_linear(linear);
    }
    if (formatChanged || alphaChanged) create_targets(targetW, targetH, true);
}

bool Renderer::Impl::editor_copy_wanted() const {
    if (!editorView || !game_targets_valid()) return false;
    // finalEncoded: the final pass already made display values (sRGB, within 1 unless it drew for an HDR output).
    return (gpu.linear() && !finalEncoded) || (finalEncoded && frameAboveWhite);
}

// While the copy does not exist yet (the first frame, after a resize or a failed make_target) the viewport shows the image itself,
// unencoded (too dark in a linear scene): better than the "no render target" text.
gpu::Image Renderer::Impl::display_image() const {
    if (!editor_copy_wanted() || !editorTarget.color.id) return final_image();
    return editorTarget.texture_image();
}

gpu::View Renderer::Impl::display_view() const {
    if (!editor_copy_wanted() || !editorTarget.color.id) return final_view();
    return editorTarget.texView;
}

// A linear scene holds linear light: shown as it is, the editor's viewport would be too dark. After the frame is drawn (and the colour
// filter, if any) the finished image is encoded into an RGBA8 copy that the interface shows. A final pass picture above paper white (an HDR
// output) is copied as it is into the 8-bit image, which clamps it to [0, 1] as present() does for an SDR output. Same orientation as
// the game image (the viewport flips it on GL), not counted in RenderStats::drawCalls. Made only when the editor asked and one of the
// two applies.
void Renderer::Impl::update_editor_copy() {
    if (!editor_copy_wanted()) {
        destroy_target(gpu.device(), editorTarget);
        return;
    }
    if (editorTarget.color.id && (editorTarget.w != final_w() || editorTarget.h != final_h()))
        destroy_target(gpu.device(), editorTarget);
    if (!editorTarget.color.id) {
        TargetDesc d;
        d.label = "editor-view";
        d.width = final_w();
        d.height = final_h();
        d.colorFormat = gpu::PixelFormat::Rgba8;
        editorTarget = make_target(gpu.device(), d);
        if (!editorTarget.valid(gpu.device())) {
            destroy_target(gpu.device(),
                           editorTarget);  // the viewport shows its "no render target" text; tried again next frame
            return;
        }
    }
    PassDesc p = pass_into(editorTarget, "editor-view");
    p.colorLoad = gpu::LoadAction::DontCare;  // every pixel is drawn
    p.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(p);
    cl.set_pipeline(gpu.blit_keep_pipeline(p.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_blit_tex] = final_view();
    b.samplers[SMP_blit_smp] = gpu.sampler(SamplerKind::Nearest);
    cl.set_bindings(b);
    blit_blit_vs_params_t u{};  // flip stays 0: the copy is stored like the game image
    apply_uniforms(cl, UB_blit_blit_vs_params, u);
    blit_blit_fs_params_t fu{};
    fu.encode[0] =
        finalEncoded ? 0.0f : 1.0f;  // linear light is encoded; the final pass's picture already holds sRGB values
    apply_uniforms(cl, UB_blit_blit_fs_params, fu);
    cl.draw(0, 3, 1);
    cl.end_pass();
}

int Renderer::Impl::game_samples() {
    const int base = gpu.sample_count();
    if (!player_features().has(Feature::XR) || !stereoView || stereoView->samples <= base) return base;
    if (!gpu.device().pixel_format_caps(gpu.scene_format()).msaa) {
        if (!warnedStereoSamples) {
            warnedStereoSamples = true;
            FA_WARN("render",
                    "Two eyes: this GPU cannot multisample the {} of the scene, so the eyes are drawn with 1 sample "
                    "instead of {} (\"xr\": {{\"msaa\"}}).",
                    pixel_format_name(gpu.scene_format()), stereoView->samples);
        }
        return base;
    }
    return stereoView->samples;
}

void Renderer::Impl::make_game_targets() {
    TargetDesc d;
    d.label = "game";
    d.width = physW;
    d.height = physH;
    d.colorFormat = gpu.scene_format();
    d.samples = game_samples();
    d.resolveAsColor = true;  // PostProcess bloom adds its glow to the resolved image
    d.depthFormat = kSceneDepthFormat;
    gameTarget = make_target(gpu.device(), d);
    gpu.set_scene_samples(gameTarget.samples);
}

bool Renderer::Impl::game_targets_valid() const { return gameTarget.valid(gpu.device()); }

void Renderer::Impl::free_read_image() {
    destroy_target(gpu.device(), readbackTarget);
    destroy_target(gpu.device(), floatTarget);
    readW = readH = 0;
}

void Renderer::Impl::destroy_targets() {
    // A step of the dynamic resolution (scaleStepOnly) changes only the render size. The slots of the view images
    // stay: render targets, probes and captures have their own size, so their images are kept as they are; a
    // CameraView's size is its rectangle times renderScale (ui2d.cpp), so view_image makes it again at the next draw
    // when the size changed. The adapted exposure is a 1x1 value and stays too (no flash at a step).
    if (!scaleStepOnly) {
        for (auto& [key, t] : viewTargets) release_view(*t);
        viewTargets.clear();
    }
    bloom.release();
    ssr.forget_targets();
    xmit.forget_targets();
    ssao.release();
    ssgi.forget_targets(scaleStepOnly);
    if (!scaleStepOnly) softRays.forget_targets();
    rtDenoiser.forget_targets();
    sceneFx.forget_targets();
    taa.forget_targets(scaleStepOnly);
    gi2d.free_images();
    fogFx.forget_targets();
    underwaterFx.forget_targets();
    volFx.forget_targets();
    sssFx.forget_targets();
    customPost.forget_targets();
    if (transients) transients->pool.clear_free();  // the bloom levels are made again, at the new size
    destroy_target(gpu.device(), lightTarget);
    for (Target& t : extraLightTargets) destroy_target(gpu.device(), t);
    lightBuffers = 0;
    lightW = lightH = 0;
    filterActive = false;
    hudActive = false;
    finalEncoded = false;
    destroy_target(gpu.device(), filterTarget);
    destroy_target(gpu.device(), hudTarget);
    // The display screen's images are made again at the next frame that has the screen on. A dynamic step moves only the size the picture is
    // drawn at (the step never happens while the low resolution is on): the screen's image and the text cells follow the design size and stay,
    // the history images hold the picture at the render size and go.
    if (scaleStepOnly)
        free_screen_history();
    else
        free_screen_targets();
    // The output-size images do not depend on the render size: a dynamic step keeps them (render_world frees them after
    // kOutputIdleFrames frames without the stage); the MetalFX images are made for the input size, so they go.
    if (scaleStepOnly) {
        free_mfx_images();
        mfxScaler.release();
    } else {
        free_output_targets();
    }
    for (Target& t : ldrMid) destroy_target(gpu.device(), t);
    if (!scaleStepOnly) {
        for (auto& [key, slot] : autoExposures)
            if (slot.exposure) slot.exposure->release();
        autoExposures.clear();
    }
    destroy_target(gpu.device(), editorTarget);
    free_stereo_images();
    free_read_image();
    destroy_target(gpu.device(), gameTarget);
}

// Makes (or keeps) the image of a CameraView: w x h pixels, drawn into with the game target's formats and sample count.
// Null (and one logged error) when the GPU cannot make it.
TextureAsset* Renderer::Impl::view_image(std::uint64_t key, int w, int h, bool renderTarget) {
    std::unique_ptr<ViewTarget>& slot = viewTargets[key];
    if (!slot) slot = std::make_unique<ViewTarget>();
    ViewTarget& t = *slot;
    t.used = true;
    if (t.main.color.id && t.w == w && t.h == h) return &t.asset;
    release_view(t);
    // R11G11B10 (a linear scene on a GPU that cannot render to RGBA16F) has no alpha: these images share the scene's format, so a
    // transparent background comes out opaque. Said once, not silently.
    if (!gpu.scene_has_alpha() && !viewAlphaWarned) {
        viewAlphaWarned = true;
        FA_WARN("render",
                "A CameraView, a render target or a world capture is drawn in R11G11B10 here (the linear scene's "
                "format on a GPU "
                "that cannot render to RGBA16F), which has no alpha: its picture has an opaque background (alpha 1)");
    }
    t.flipCopy = renderTarget && gpu.is_gl();
    TargetDesc d;
    d.label = "view";
    d.width = w;
    d.height = h;
    d.colorFormat = gpu.scene_format();
    d.samples = gpu.sample_count();
    d.resolveAsColor =
        true;  // capture_camera's custom passes draw into the resolved image, as the bloom does in the game's
    d.depthFormat = kSceneDepthFormat;
    t.main = make_target(gpu.device(), d);
    if (!t.main.valid(gpu.device())) {
        if (!viewWarned)
            FA_ERROR("render", "Cannot create the {}x{} image of a CameraView; the widget draws only its background", w,
                     h);
        viewWarned = true;
        release_view(t);
        return nullptr;
    }
    if (t.flipCopy) {
        TargetDesc fd;
        fd.label = "target-flipped";
        fd.width = w;
        fd.height = h;
        fd.colorFormat = gpu.scene_format();
        t.flip = make_target(gpu.device(), fd);
        if (!t.flip.valid(gpu.device())) {
            if (!viewWarned) FA_ERROR("render", "Cannot create the {}x{} image of a render target", w, h);
            viewWarned = true;
            release_view(t);
            return nullptr;
        }
    }
    t.w = w;
    t.h = h;
    t.asset = TextureAsset{};
    t.asset.path = renderTarget ? "target" : "view";
    t.asset.enc =
        TexEncoding::Scene;  // holds the scene's own values (linear in a linear scene): never converted when sampled
    t.asset.image = t.flipCopy ? t.flip.color : t.main.texture_image();
    t.asset.view = t.flipCopy ? t.flip.texView : t.main.texView;
    t.asset.width = w;
    t.asset.height = h;
    t.asset.live = true;
    return &t.asset;
}

void Renderer::Impl::release_view(ViewTarget& t) {
    destroy_target(gpu.device(), t.main);
    destroy_target(gpu.device(), t.flip);
    t.w = t.h = 0;
    t.asset = TextureAsset{};
}

// Frees the images no CameraView asked for in this frame (the widget is gone, hidden or shows no camera any more).
void Renderer::Impl::release_unused_views() {
    for (auto it = viewTargets.begin(); it != viewTargets.end();) {
        if (it->second->used) {
            it->second->used = false;
            ++it;
        } else {
            release_view(*it->second);
            it = viewTargets.erase(it);
        }
    }
}

// ---- Camera.renderTarget
// -------------------------------------------------------------------------------------------------

void Renderer::Impl::warn_target_once(const std::string& key, const std::string& message, const std::string& hint) {
    if (!targetWarned.insert(key).second) return;
    FA_ERROR("render", "{}. Hint: {}", message, hint);
}

// The active cameras with a Camera.renderTarget: valid, one per name, each with its image (made here, so the textures
// exist before any gather asks for them). The images of the cameras that are gone are freed at the end of the frame.
void Renderer::Impl::collect_targets(World& world) {
    targetCams.clear();
    targetByName.clear();
    targetByAsset.clear();
    if (selfSentinel.path.empty()) {  // the checker under another address: a camera that shows its own target gets this
        selfSentinel = *assets->placeholder();
        selfSentinel.path = "target-self";
    }
    world.each<Camera>([&](Entity e, Camera& c) {
        if (c.renderTarget.empty() || !entity_active(world, e)) return;
        const std::string who = "Camera '" + world.id_of(e) + "'";
        Camera probe = c;
        probe.renderTargetSize = Vec2{1, 1};
        if (const std::string problem = camera_render_target_problem(probe); !problem.empty()) {
            warn_target_once(
                "name:" + std::to_string(e.bits()) + c.renderTarget, who + ": " + problem + "; the camera is not drawn",
                "Camera.renderTarget is a short name of letters, digits, '_', '-' and '.' (up to 64 characters).");
            return;
        }
        if (targetByName.count(c.renderTarget)) {
            const TargetCam& first = targetCams[std::size_t(targetByName[c.renderTarget])];
            warn_target_once("dup:" + c.renderTarget,
                             who + " renders into target '" + c.renderTarget + "', which Camera '" +
                                 world.id_of(first.entity) + "' already renders into; this camera is not drawn",
                             "Give every render-target camera its own renderTarget name, or deactivate one of them.");
            return;
        }
        int w = 1, h = 1;
        bool clamped = false;
        camera_render_target_pixels(c, w, h, &clamped);
        if (clamped) {
            const Vec2 sz = c.renderTargetSize;
            warn_target_once("size:" + std::to_string(e.bits()) + std::to_string(w) + "x" + std::to_string(h),
                             who + ": Camera.renderTargetSize is [" + std::to_string(sz.x) + ", " +
                                 std::to_string(sz.y) + "], the texture is made " + std::to_string(w) + " x " +
                                 std::to_string(h),
                             "renderTargetSize is [width, height] in pixels, each 1..4096.");
        }
        const std::uint64_t key =
            (1ull << 63) | std::uint64_t(std::hash<std::string>{}(c.renderTarget) & 0x7fffffffffffffffull);
        TextureAsset* asset = view_image(key, w, h, true);
        if (!asset) return;
        targetByName[c.renderTarget] = int(targetCams.size());
        targetByAsset[asset] = int(targetCams.size());
        targetCams.push_back(TargetCam{e, c.renderTarget, w, h, key, c.depth, asset});
    });
}

void Renderer::Impl::set_target_self(const std::string& name) {
    if (name == targetSelf) return;
    targetSelf = name;
    assets->drop_material_cache();
}

// What texture("target:<name>") answers: the target's live texture; the checker (selfSentinel) for the camera that
// draws that very target (a pass cannot sample the image it writes); null when no camera renders into the name.
TextureAsset* Renderer::Impl::resolve_target(const std::string& name) {
    auto it = targetByName.find(name);
    if (it == targetByName.end()) return nullptr;
    if (name == targetSelf) return &selfSentinel;
    return targetCams[std::size_t(it->second)].asset;
}

// GL stores render targets bottom-up: copy the finished picture the right way up into the image the texture asset
// samples.
void Renderer::Impl::flip_copy(ViewTarget& t) {
    if (!t.flipCopy || !t.flip.color.id || !gpu.colorfilter_ready())
        return;  // the copy draws with the colour filter's shader
    PassDesc p = pass_into(t.flip, "target-flip");
    p.colorLoad = gpu::LoadAction::DontCare;  // every pixel is drawn
    p.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(p);
    cl.set_pipeline(gpu.colorfilter_pipeline(p.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_colorfilter_tex] = t.main.texView;
    b.samplers[SMP_colorfilter_smp] = gpu.sampler(SamplerKind::Nearest);
    cl.set_bindings(b);
    colorfilter_colorfilter_vs_params_t vu{};
    vu.flip[0] = 0.0f;  // the filter's own flip (1 on GL) reads the target as it is stored; 0 turns it
    apply_uniforms(cl, UB_colorfilter_colorfilter_vs_params, vu);
    colorfilter_colorfilter_params_t fu{};
    fu.p[0] = 0.0f;  // mode 0: a plain copy with the alpha
    apply_uniforms(cl, UB_colorfilter_colorfilter_params, fu);
    cl.draw(0, 3, 1);
    cl.end_pass();
    ++stats.drawCalls;
}

// Makes (or keeps) the light buffer: `scale` times the size of the game target, in the format the GPU draws lights in.
// False (and one logged error) when it cannot be created: lit visuals then use the per-pixel path.
bool Renderer::Impl::ensure_light_target(float scale, int buffers) {
    if (lightTargetFailed) return false;
    buffers = std::clamp(buffers, 1, kMaxLightBuffers2D);
    const int w = std::max(1, int(std::lround(double(physW) * double(scale))));
    const int h = std::max(1, int(std::lround(double(physH) * double(scale))));
    const gpu::PixelFormat fmt = gpu.light_format();
    if (lightTarget.color.id && lightW == w && lightH == h && lightImgFormat == fmt && lightBuffers >= buffers)
        return true;
    // M74: a size or format change remakes every buffer; a frame that needs more sets of lights only adds the missing ones.
    const bool remake = !(lightTarget.color.id && lightW == w && lightH == h && lightImgFormat == fmt);
    if (remake) {
        destroy_target(gpu.device(), lightTarget);
        for (Target& t : extraLightTargets) destroy_target(gpu.device(), t);
        lightBuffers = 0;
    }
    TargetDesc d;
    d.label = "light-buffer";
    d.width = w;
    d.height = h;
    d.colorFormat = fmt;
    for (int i = lightBuffers; i < buffers; ++i) {
        Target& t = i == 0 ? lightTarget : extraLightTargets[i - 1];
        t = make_target(gpu.device(), d);
        if (!t.valid(gpu.device())) {
            FA_ERROR(
                "render",
                "Cannot create the {}x{} 2D light buffer; lit visuals are shaded per pixel by the first {} lights only",
                w, h, kDirectLights2D);
            destroy_target(gpu.device(), lightTarget);
            for (Target& e : extraLightTargets) destroy_target(gpu.device(), e);
            lightBuffers = 0;
            lightTargetFailed = true;
            return false;
        }
        lightBuffers = i + 1;
    }
    lightW = w;
    lightH = h;
    lightImgFormat = fmt;
    return true;
}

// The image of the frame's shadow rows (Frame::shadowData); an empty view when no light casts a shadow. Immutable: a
// new image is made only when the rows changed (a light moved, a tile was edited), so a still scene uploads nothing.
// The jobs of a frame are planned before any draws, so the image returned stays valid until the frame graph ran: a slot
// used in this frame (frameSerial) is never replaced in it. The result does not depend on timing: a hit is by key, a
// miss replaces the slot with the lowest usedFrame (the first of them), or adds one when all were used this frame.
gpu::View Renderer::Impl::upload_shadow_rows(const Frame& fr) {
    if (fr.shadowRows <= 0) return gpu::View{};
    for (ShadowRowsSlot& s : shadowRowsRing)
        if (s.view.id && s.key == fr.shadowKey) {
            s.usedFrame = frameSerial;
            return s.view;
        }
    ShadowRowsSlot* victim = nullptr;
    if (shadowRowsRing.size() >= kShadowRowsRing) {
        for (ShadowRowsSlot& s : shadowRowsRing)
            if (s.usedFrame != frameSerial && (!victim || s.usedFrame < victim->usedFrame)) victim = &s;
    }
    if (!victim) {  // room left, or every slot is in use by a job of this frame: one more slot
        shadowRowsRing.emplace_back();
        victim = &shadowRowsRing.back();
    }
    ShadowRowsSlot& slot = *victim;
    gpu::Device& device = gpu.device();
    if (slot.view.id) device.destroy_view(slot.view);
    if (slot.img.id) device.destroy_image(slot.img);
    gpu::ImageDesc d;
    d.width = kShadowAngles;
    d.height = fr.shadowRows;
    d.pixelFormat = gpu::PixelFormat::Rgba8;
    d.data.mipLevels[0] = gpu::Range{fr.shadowData.data(), fr.shadowData.size()};
    d.label = "light-shadow-rows";
    slot.img = device.make_image(d);
    ++shadowRowUploads;
    gpu::ViewDesc tv;
    tv.texture.image = slot.img;
    tv.label = "light-shadow-rows-tex";
    slot.view = device.make_view(tv);
    slot.key = fr.shadowKey;
    slot.usedFrame = frameSerial;
    return slot.view;
}

// Called when a frame starts (nothing planned yet uses a slot; frameSerial is the new frame's, so the last one is
// frameSerial - 1): drops the slots a frame with many jobs added beyond what the scene keeps using, the least recently
// used first, so the memory is bounded again. The ring is kept as large as the most slots one frame used in the last
// kShadowTrimWindow frames (and at least kShadowRowsRing): trimming right back to kShadowRowsRing would upload the images
// beyond it again every frame of a scene with more stable keys than that.
void Renderer::Impl::trim_shadow_rows() {
    std::size_t usedLast = 0;
    for (const ShadowRowsSlot& s : shadowRowsRing)
        if (s.usedFrame + 1 == frameSerial) ++usedLast;
    shadowRowsPeak = std::max(shadowRowsPeak, usedLast);
    shadowRowsKeep = std::max(shadowRowsKeep, std::max(kShadowRowsRing, usedLast));
    if (++shadowRowsWindow >= kShadowTrimWindow) {  // a quiet window: the ring may shrink to what the window needed
        shadowRowsKeep = std::max(kShadowRowsRing, shadowRowsPeak);
        shadowRowsPeak = 0;
        shadowRowsWindow = 0;
    }
    while (shadowRowsRing.size() > shadowRowsKeep) {
        auto oldest = shadowRowsRing.begin();
        for (auto it = shadowRowsRing.begin(); it != shadowRowsRing.end(); ++it)
            if (it->usedFrame < oldest->usedFrame) oldest = it;
        if (oldest->view.id) gpu.device().destroy_view(oldest->view);
        if (oldest->img.id) gpu.device().destroy_image(oldest->img);
        shadowRowsRing.erase(oldest);
    }
}

void Renderer::Impl::destroy_light_resources() {
    destroy_target(gpu.device(), cookieTarget);
    cookieStamp.clear();
    for (ShadowRowsSlot& s : shadowRowsRing) {
        if (s.view.id) gpu.device().destroy_view(s.view);
        if (s.img.id) gpu.device().destroy_image(s.img);
    }
    shadowRowsRing.clear();
    shadowRowsKeep = kShadowRowsRing;
    shadowRowsPeak = 0;
    shadowRowsWindow = 0;
}

// Makes (or keeps) the image the final pass or the colour filter draws into. False (and one logged error) when the GPU cannot make
// it: the game is then drawn without them. It is the frame's output while filterActive: present() and capture() sample it after the
// frame graph ran, so it is an imported target of the graph and not a transient of the pool.
bool Renderer::Impl::ensure_filter_target() {
    if (filterTarget.color.id) return true;
    TargetDesc d;
    d.label = "game-filtered";
    d.width = physW;
    d.height = physH;
    d.colorFormat = gpu.display_format();
    filterTarget = make_target(gpu.device(), d);
    if (!filterTarget.valid(gpu.device())) {
        FA_ERROR(
            "render",
            "Post-processing (PostProcess, PostProcess.colorFilter): cannot create the {}x{} target; the game is drawn "
            "without it",
            physW, physH);
        destroy_target(gpu.device(), filterTarget);
        return false;
    }
    return true;
}

// Makes (or keeps) the image the final pass writes when the screen-space items are drawn over it: a game target without the bloom's
// resolve-as-colour view, so the pipelines of the game (same colour and depth formats, same sample count) draw into it too.
bool Renderer::Impl::ensure_hud_target() {
    if (hudTarget.color.id) return true;
    TargetDesc d;
    d.label = "game-post";
    d.width = physW;
    d.height = physH;
    d.colorFormat = gpu.display_format();
    d.samples = game_samples();
    d.depthFormat = kSceneDepthFormat;
    hudTarget = make_target(gpu.device(), d);
    if (!hudTarget.valid(gpu.device())) {
        FA_ERROR("render",
                 "Post-processing: cannot create the {}x{} target the interface is drawn into after the final pass; "
                 "the interface is "
                 "drawn into the game picture instead",
                 physW, physH);
        destroy_target(gpu.device(), hudTarget);
        return false;
    }
    return true;
}

// Makes (or keeps) the first `count` (0..2) of the images a final pass cut by custom passes goes through (ldrMid, in
// Gpu::ldr_cut_format): one cut needs one, two or more need both. False (and one logged error) when the GPU cannot make
// them: the custom passes of the display-referred places are then not drawn. An image nobody asked for for a while is
// freed (release_idle_ldr_targets).
bool Renderer::Impl::ensure_ldr_targets(int count) {
    if (count <= 0) return true;
    ldrUsedFrame = frameSerial;
    count = std::min(count, 2);
    bool all = true;
    // They hold display values: the display format, and a float one when the window is HDR (Gpu::ldr_cut_format). A
    // change of the output makes them again.
    const gpu::PixelFormat format = gpu.ldr_cut_format(frameOutput.extended());
    for (int i = 0; i < count; ++i) {
        if (ldrMid[i].valid(gpu.device()) && ldrMid[i].format.color == format) continue;
        destroy_target(gpu.device(), ldrMid[i]);
        TargetDesc d;
        d.label = i == 0 ? "post-mid-0" : "post-mid-1";
        d.width = physW;
        d.height = physH;
        d.colorFormat = format;
        ldrMid[i] = make_target(gpu.device(), d);
        all = all && ldrMid[i].valid(gpu.device());
    }
    if (all) return true;
    for (Target& t : ldrMid) destroy_target(gpu.device(), t);
    if (!ldrWarned) {
        ldrWarned = true;
        FA_ERROR(
            "render",
            "Custom post passes after the tonemap: cannot create the two {}x{} images the final pass is cut through; "
            "those passes are not drawn. Hint: lower the render scale, or move the entries of "
            "PostProcess.customPasses to a place before the tonemap (\"before:tonemap\").",
            physW, physH);
    }
    return false;
}

// Frees the images of the cut final pass (ldrMid) once no frame has used them for kLdrIdleFrames frames (a 4K image of
// a float format is 130 MB); called once per frame, after its graph ran.
void Renderer::Impl::release_idle_ldr_targets() {
    if (!ldrMid[0].valid(gpu.device()) && !ldrMid[1].valid(gpu.device())) return;
    if (ldrUsedFrame == frameSerial) {
        ldrIdle = 0;
        return;
    }
    if (++ldrIdle < kLdrIdleFrames) return;
    ldrIdle = 0;
    for (Target& t : ldrMid) destroy_target(gpu.device(), t);
}

// Draws `src` through post.glsl into `dst` (ensure_filter_target / ensure_hud_target made it).
void Renderer::Impl::post_pass(const PostPlan& pp, bool finalPass, int filter, bool autoExposure, gpu::View src,
                               gpu::View expo, gpu::View aux, Target& dst, const char* label, bool keepMsaa,
                               const PostRect& rect, bool load, const PostSlice& slice) {
    PassDesc p = pass_into(dst, label);
    p.colorLoad = load ? gpu::LoadAction::Load : gpu::LoadAction::DontCare;  // else every pixel is drawn
    p.colorStore = (dst.samples > 1 && !keepMsaa) ? gpu::StoreAction::DontCare : gpu::StoreAction::Store;
    run_post_pass(gpu, pp, finalPass, filter, autoExposure, p, src, expo, assets->white()->view, aux, dst.w, dst.h,
                  frameOutput, rect, slice);
    ++stats.drawCalls;
    // A colour filter clamps to paper white (also when it follows the HDR picture); the conversion alone goes above it.
    // A piece that does not end the final pass leaves it to the last one.
    if (!slice.tail()) return;
    if (filter != 0)
        frameAboveWhite = false;
    else if (finalPass && pp.convert() && frameOutput.extended())
        frameAboveWhite = true;
}

// The 8-bit picture the screen shows. A gamma RGBA8 scene is read as it is. An SRGB8A8 scene holds the encoded bytes already (the GPU
// encoded them when they were drawn), so they are read as they are too, except `premultiplied` (a world capture on a transparent
// background): the colour must be un-premultiplied in linear light, which only the copy below does. Anything else (a float scene,
// a linear scene in plain RGBA8) goes through blit_keep, which encodes linear light to sRGB when the scene is linear.
bool Renderer::Impl::read_rgba8(gpu::Image image, gpu::View view, int w, int h, std::vector<std::uint8_t>& out,
                                std::string* error, bool premultiplied, bool displayValues) {
    const gpu::PixelFormat sf = gpu.scene_format();
    if ((sf == gpu::PixelFormat::Rgba8 && !gpu.linear()) || (sf == gpu::PixelFormat::Srgb8A8 && !premultiplied))
        return render::result_ok(gpu.device().read_image_rgba8(image, w, h, out), error);
    if (!readbackTarget.color.id || readW != w || readH != h) {
        free_read_image();
        TargetDesc d;
        d.label = "readback-rgba8";
        d.width = w;
        d.height = h;
        d.colorFormat = gpu::PixelFormat::Rgba8;
        d.texture = false;  // only drawn into and read back
        readbackTarget = make_target(gpu.device(), d);
        if (!readbackTarget.valid(gpu.device())) {
            if (error)
                *error = std::format("the {}x{} image for reading the frame back as 8-bit colour could not be created "
                                     "(out of GPU memory?)",
                                     w, h);
            free_read_image();
            return false;
        }
        readW = w;
        readH = h;
    }
    PassDesc p = pass_into(readbackTarget, "readback-rgba8");
    p.colorLoad = gpu::LoadAction::DontCare;  // every pixel is drawn
    p.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(p);
    cl.set_pipeline(gpu.blit_keep_pipeline(p.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_blit_tex] = view;
    b.samplers[SMP_blit_smp] = gpu.sampler(SamplerKind::Nearest);
    cl.set_bindings(b);
    blit_blit_vs_params_t u{};
    u.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
    apply_uniforms(cl, UB_blit_blit_vs_params, u);
    blit_blit_fs_params_t fu{};
    fu.encode[0] =
        gpu.linear() && !displayValues ? 1.0f : 0.0f;  // linear light -> sRGB; display values stay (present_params)
    fu.encode[1] = premultiplied ? 1.0f : 0.0f;
    apply_uniforms(cl, UB_blit_blit_fs_params, fu);
    cl.draw(0, 3, 1);
    cl.end_pass();
    // The read-back waits for the GPU and on Metal only a commit submits the copy (see Renderer::capture()).
    gpu.commit_frame();
    gpu.note_commit();
    return render::result_ok(gpu.device().read_image_rgba8(readbackTarget.color, w, h, out), error);
}

// Makes (or keeps) the shadow atlas, at least `width` x `height` texels (the part of the atlas the frame's layout uses). False when the
// GPU cannot make it (or cannot do shadows): the frame is then drawn without shadows, with one logged warning, and the creation is not
// tried again until the game target is resized or rescaled (a missing shadow map would otherwise make the frame graph refuse every
// frame). A bigger one replaces the old one, which the earlier jobs of the frame may still draw into: it is kept until the next frame
// (free_retired_shadow_targets). FA_SHADOW_MAP=invalid is a test hook: it makes the creation fail on a GPU that never would.
bool Renderer::Impl::create_shadow_targets(int width, int height) {
    if (shadowTargetFailed) return false;
    if (!gpu.shadows_supported()) {
        if (!warnedNoFloat32) {
            warnedNoFloat32 = true;
            FA_WARN("render",
                    "This GPU cannot sample 32-bit float render targets, which the shadow atlas is drawn into: the "
                    "scene is drawn "
                    "without shadows (Light.castShadows has no effect here). Hint: render.supports with the feature "
                    "cascadedShadows (it needs float32Targets) says so before a scene is run.");
        }
        return false;
    }
    const int limit = std::max(64, gpu.device().limits().maxImageSize2d);
    width = std::clamp(width, 64, limit);
    height = std::clamp(height, 64, limit);
    if (shadowTarget.color.id && shadowTarget.w >= width && shadowTarget.h >= height) return true;
    TargetDesc d;
    d.label = "shadow";
    d.width = std::max(width, shadowTarget.color.id ? shadowTarget.w : 0);
    d.height = std::max(height, shadowTarget.color.id ? shadowTarget.h : 0);
    d.colorFormat = gpu::PixelFormat::R32F;
    d.depthFormat = gpu::PixelFormat::Depth;
    // 4 bytes of colour and 4 of depth per texel, in 64 bits: a refused size fails here, not inside the driver.
    if (std::uint64_t(d.width) * std::uint64_t(d.height) * 8u > kShadowAtlasMaxBytes) {
        shadowTargetFailed = true;
        FA_WARN("render",
                "The {}x{} shadow atlas needs more than {} MB: the game is drawn without shadows (lower "
                "SceneSettings.shadowAtlasSize)",
                d.width, d.height, kShadowAtlasMaxBytes >> 20);
        return false;
    }
    Target made = make_target(gpu.device(), d);
    const char* hook = std::getenv("FA_SHADOW_MAP");
    if (made.valid(gpu.device()) && !(hook && std::string(hook) == "invalid")) {
        if (shadowTarget.color.id) shadowRetired.push_back(shadowTarget);
        shadowTarget = made;
        return true;
    }
    destroy_target(gpu.device(), made);
    shadowTargetFailed = true;
    FA_WARN("render",
            "Cannot create the {}x{} shadow atlas (R32F colour + depth): the game is drawn without shadows "
            "(Light.castShadows has no effect on this GPU)",
            d.width, d.height);
    return false;
}

void Renderer::Impl::free_retired_shadow_targets() {
    for (Target& t : shadowRetired) destroy_target(gpu.device(), t);
    shadowRetired.clear();
}

}  // namespace fa
