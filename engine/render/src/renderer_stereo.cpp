// Two eyes (Renderer::set_stereo; docs/design/XR.md): the head camera planned twice in one frame graph, each eye's picture
// copied into its own image, and one eye cropped into the window's image with the screen-space items over it.
#include "renderer_impl.h"

#include "fa/platform/xr.h"

#include "postprocess_resolve.h"
#include "renderer_comfort.h"

#include <algorithm>
#include <cmath>
#include <string>

namespace fa {

namespace {

constexpr int kEyeMin = 16, kEyeMax = 8192;

// What the eyes leave out unless StereoView::screenEffects: each one moves or shades the picture by where a pixel is on the
// screen, which the two eyes do not share.
constexpr PostEffect kScreenEffects[] = {
    PostEffect::DepthOfField,        PostEffect::MotionBlur,     PostEffect::FilmGrain,  PostEffect::Vignette,
    PostEffect::ChromaticAberration, PostEffect::LensDistortion, PostEffect::RadialBlur, PostEffect::SunShafts};

}  // namespace

// With MSAA the eyes keep what needs no copy of the depth (the forward path a tile GPU draws well): the effects that
// read it are off, said once. (The underwater view's bit only tunes what the engine draws by itself.)
void Renderer::Impl::drop_depth_effects(PostStack& stack) {
    std::string off;
    for (int i = 0; i < kPostEffectCount; ++i) {
        const PostEffect effect = PostEffect(i);
        if (effect == PostEffect::Underwater || !post_effect_needs_depth(effect) || !stack.has(effect)) continue;
        stack.mask &= ~(1u << i);
        if (!off.empty()) off += ", ";
        off += post_effect_name(effect);
    }
    if (off.empty() || warnedStereoEffects) return;
    warnedStereoEffects = true;
    FA_INFO("render",
            "Two eyes with {}x MSAA: {} read the depth of the scene and are not drawn. Hint: \"xr\": {{\"msaa\": 1}} "
            "draws them.",
            gameTarget.samples, off);
}

void Renderer::set_stereo(const render::StereoView* view) {
    if (!initialized() || !player_features().has(Feature::XR)) return;  // (a build without XR drops the rest)
    Impl& im = *impl_;
    if (!view) {
        if (!im.stereoView) return;
        im.stereoView.reset();
        im.stereoFrame.reset();
        im.free_stereo_images();
        im.create_targets(im.targetW, im.targetH);
        return;
    }
    render::StereoView v = *view;
    v.width = std::clamp(v.width, kEyeMin, kEyeMax);
    v.height = std::clamp(v.height, kEyeMin, kEyeMax);
    v.samples = v.samples >= 4 ? 4 : v.samples >= 2 ? 2 : 1;
    const bool resize = !im.stereoView || im.stereoView->width != v.width || im.stereoView->height != v.height ||
                        im.stereoView->samples != v.samples;
    im.stereoView = v;
    if (resize) im.create_targets(im.targetW, im.targetH);
}

bool Renderer::stereo() const { return impl_ && impl_->stereoView.has_value(); }

std::string Renderer::foveation_block() const {
    if (!initialized()) return "the renderer has no graphics";
    const gpu::Device& device = impl_->gpu.device();
    if (device.features().shadingRateImage) return {};
    const std::string backend = device.info().name;
    if (backend == "vulkan")
        return "this GPU has no shading rate attachment (VK_KHR_fragment_shading_rate, attachmentFragmentShadingRate)";
    if (backend == "d3d12") return "this GPU has no shading rate image (D3D12 variable rate shading tier 2)";
    return "the " + backend + " GPU layer has no variable rate shading (Vulkan and D3D12 have it)";
}

bool Renderer::capture_eye(int eye, Image& out, std::string* error) {
    if (!initialized() || !impl_->eyesDrawn || eye < 0 || eye > 1) {
        if (error) *error = "there is no eye picture: the last frame was not drawn in two eyes";
        return false;
    }
    Impl& im = *impl_;
    if (!im.gpu.committed()) {  // as capture()
        im.gpu.commit_frame();
        im.gpu.note_commit();
    }
    const Target& t = im.eyeImage[std::size_t(eye)];
    std::vector<std::uint8_t> px;
    if (!im.read_rgba8(t.texture_image(), t.texView, t.w, t.h, px, error, false, true)) return false;
    out.width = t.w;
    out.height = t.h;
    out.rgba = std::move(px);
    return true;
}

bool Renderer::eye_images(xr::EyeImages& out) {
    out = {};
    if (!initialized()) return false;
    Impl& im = *impl_;
    if (!im.gpu.committed()) {  // as capture_eye(): the compositor's command buffer goes behind the eyes' one
        im.gpu.commit_frame();
        im.gpu.note_commit();
    }
    im.inFrame = false;
    if (!im.eyesDrawn) return false;
    const gpu::Device& device = im.gpu.device();
    for (std::size_t i = 0; i < out.color.size(); ++i) {
        out.color[i] = device.native_image(im.eyeImage[i].texture_image()).texture;
        if (im.eyeDepthDrawn) out.depth[i] = device.native_image(im.eyeDepth[i].texture_image()).texture;
    }
    out.nearZ = im.eyeDepthNear;
    out.farZ = im.eyeDepthFar;
    return out.color[0] != nullptr && out.color[1] != nullptr;
}

bool Renderer::Impl::stereo_prepare(World& world) {
    stereoFrame.reset();
    mirrorActive = false;
    const render::StereoView& v = *stereoView;
    CameraInfo head;
    const bool found = world.alive(v.head) && world.get<Camera>(v.head);
    if (found) head = build_camera(world, v.head, nullptr, false, true, v.hasHeadPlace ? &v.headPlace : nullptr);
    if (!found || !head.perspective) {
        if (!warnedStereoHead) {
            warnedStereoHead = true;
            FA_WARN("render",
                    "Two eyes were asked for and the head camera is missing or orthographic: the frame is drawn flat. "
                    "Hint: XROrigin.camera names a Camera with projection \"perspective\".");
        }
        stereoView.reset();
        free_stereo_images();
        create_targets(targetW, targetH);
        return false;
    }
    const bool z01 = gpu.depth_zero_to_one();
    const float nearP = v.nearClip > 0.0f ? v.nearClip : head.nearPlane;
    const float farP = std::max(v.farClip > 0.0f ? v.farClip : head.farPlane, nearP + 0.01f);
    const Mat4 headToWorld = head.view.inverse();
    StereoFrame& sf = stereoFrame.emplace();
    sf.head = head;

    // The matrices of a camera `view` with a lens of four angles.
    const auto lens = [&](CameraInfo& c, const Mat4& view, float left, float right, float up, float down, float zNear,
                          float zFar) {
        c.view = view;
        c.proj = Mat4::frustum_angles(left, right, up, down, zNear, zFar, z01);
        c.viewProj = c.proj * c.view;
        c.invViewProj = c.viewProj.inverse();
        c.drawProj = c.proj;
        c.drawViewProj = c.viewProj;
        c.drawInvViewProj = c.invViewProj;
        c.queryViewProj = Mat4::frustum_angles(left, right, up, down, zNear, zFar, false) * c.view;
        c.queryInvViewProj = c.queryViewProj.inverse();
        c.jitterPx = Vec2{0, 0};
        c.jitterNdc = Vec2{0, 0};
        c.fov = degrees(up - down);
        c.nearPlane = zNear;
        c.farPlane = zFar;
        c.viewport = Rect{0, 0, 1, 1};  // an eye has its whole image, whatever part of the window the camera has
    };

    // The tangents of a frustum that holds what both eyes see, and how far behind the head its apex must be for that.
    float right = 0.05f, left = -0.05f, up = 0.05f, down = -0.05f;
    for (const render::StereoEye& e : v.eyes) {
        for (const float x : {e.left, e.right}) {
            for (const float y : {e.down, e.up}) {
                const Vec3 d = e.turn.rotate(Vec3{std::tan(x), std::tan(y), -1.0f});
                const float ahead = std::max(-d.z, 0.05f);
                right = std::max(right, d.x / ahead);
                left = std::min(left, d.x / ahead);
                up = std::max(up, d.y / ahead);
                down = std::min(down, d.y / ahead);
            }
        }
    }
    float back = 0.0f;
    for (const render::StereoEye& e : v.eyes) {
        const Vec3 o = e.offset;
        back = std::max(back, std::max({o.x / right, o.x / left, o.y / up, o.y / down}) + o.z);
    }

    for (int i = 0; i < 2; ++i) {
        const render::StereoEye& e = v.eyes[std::size_t(i)];
        CameraInfo& c = sf.eyes[std::size_t(i)];
        c = head;
        const Mat4 eyeToHead = Mat4::translate(e.offset) * Mat4::from_quat(e.turn);
        lens(c, eyeToHead.inverse() * head.view, e.left, e.right, e.up, e.down, nearP, farP);
        c.position = headToWorld.transform_point(e.offset);
        c.right = normalize(headToWorld.transform_dir(e.turn.rotate(Vec3{1, 0, 0})));
        c.up = normalize(headToWorld.transform_dir(e.turn.rotate(Vec3{0, 1, 0})));
        c.forward = normalize(headToWorld.transform_dir(e.turn.rotate(Vec3{0, 0, -1})));
        c.apply_jitter(head.jitterPx, float(physW), float(physH));
        if (c.postStack) {
            auto stack = std::make_shared<PostStack>(*c.postStack);
            if (!v.screenEffects)
                for (const PostEffect effect : kScreenEffects) stack->mask &= ~(1u << int(effect));
            if (gameTarget.samples > 1) drop_depth_effects(*stack);
            // Temporal antialiasing would resolve the colour over frames and leave the coverage of one jittered frame.
            if (see_through()) stack->mask &= ~(1u << int(PostEffect::TemporalAA));
            c.postStack = std::move(stack);
        }
        // Both eyes alike, around where the head looks (an eye's lens is not centred).
        const Vec4 ahead = c.viewProj * Vec4{head.position + head.forward, 1.0f};
        const Vec2 middle =
            ahead.w > 0.0f ? Vec2{0.5f + 0.5f * ahead.x / ahead.w, 0.5f - 0.5f * ahead.y / ahead.w} : Vec2{0.5f, 0.5f};
        apply_comfort_vignette(world, head.entity, c.postStack, middle);
    }

    sf.cull = head;
    sf.cull.postStack = sf.eyes[0].postStack;
    // Rooms and portals are walked from one point, and an eye sees round a door frame that the head does not.
    sf.cull.areaCulling = false;
    lens(sf.cull, Mat4::translate(Vec3{0, 0, -back}) * head.view, std::atan(left), std::atan(right), std::atan(up),
         std::atan(down), nearP, farP + back);
    return true;
}

bool Renderer::Impl::make_stereo_images(int mirrorW, int mirrorH) {
    const auto fit = [this](Target& t, int w, int h, const char* label) {
        if (t.color.id && t.w == w && t.h == h) return true;
        destroy_target(gpu.device(), t);
        TargetDesc d;
        d.label = label;
        d.width = w;
        d.height = h;
        d.colorFormat = gpu::PixelFormat::Rgba8;
        d.depthFormat = kSceneDepthFormat;  // the screen-space items are drawn into it
        t = make_target(gpu.device(), d);
        if (t.valid(gpu.device())) return true;
        destroy_target(gpu.device(), t);
        FA_ERROR("render", "Two eyes: cannot create the {}x{} image of '{}'", w, h, label);
        return false;
    };
    return fit(eyeImage[0], physW, physH, "eye-left") && fit(eyeImage[1], physW, physH, "eye-right") &&
           fit(mirrorImage, mirrorW, mirrorH, "eye-mirror");
}

void Renderer::Impl::split_eye(int eye) {
    blit_into(gameTarget, stereoWide.texView, false, Vec4{eye == 1 ? 0.5f : 0.0f, 0.0f, 0.5f, 1.0f}, "eye-split");
}

void Renderer::Impl::free_stereo_images() {
    free_rate_images();
    destroy_target(gpu.device(), stereoWide);
    for (Target& t : eyeImage) destroy_target(gpu.device(), t);
    destroy_target(gpu.device(), mirrorImage);
    destroy_target(gpu.device(), panelImage);
    for (Target& t : eyeDepth) destroy_target(gpu.device(), t);
    panelFailedW = panelFailedH = eyeDepthFailedW = eyeDepthFailedH = 0;
    eyeDepthDrawn = false;
    xrQuads.clear();
    seeThroughFx.free_targets(gpu.device());
    eyesDrawn = false;
    mirrorActive = false;
}

// `src` (the part `region` of it, in uv: x, y, width, height) over the whole of `dst`, stored as `src` is (GL: bottom row
// first). `decode`: `dst` is an sRGB format, which encodes what is written to it.
void Renderer::Impl::blit_into(Target& dst, gpu::View src, bool encode, const Vec4& region, const char* label,
                               bool decode, bool premultiplied, bool texelForTexel) {
    PassDesc p = pass_into(dst, label);
    p.colorLoad = gpu::LoadAction::DontCare;
    p.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(p);
    cl.set_pipeline(gpu.blit_keep_pipeline(p.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_blit_tex] = src;
    // A copy of the same size takes each texel as it is: filtering, however little off its centre, mixes in the next.
    b.samplers[SMP_blit_smp] = gpu.sampler(texelForTexel ? SamplerKind::Nearest : SamplerKind::Linear);
    cl.set_bindings(b);
    blit_blit_vs_params_t u{};
    u.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;  // 0 turns the picture upside down on GL
    u.region[0] = region.x;
    u.region[1] = region.y;
    u.region[2] = region.z;
    u.region[3] = region.w;
    apply_uniforms(cl, UB_blit_blit_vs_params, u);
    blit_blit_fs_params_t fu{};
    fu.encode[0] = premultiplied ? -2.0f : decode ? -1.0f : encode ? 1.0f : 0.0f;
    apply_uniforms(cl, UB_blit_blit_fs_params, fu);
    cl.draw(0, 3, 1);
    cl.end_pass();
}

void Renderer::Impl::plan_stereo(World& world, Frame& left, Frame& right, Frame* hudFrame,
                                 const std::vector<std::uint64_t>& shows) {
    const JobEnv window = job_env();
    const float scale = renderScale;
    const int mirrorW = std::max(1, int(std::lround(double(window.targetW) * scale)));
    const int mirrorH = std::max(1, int(std::lround(double(window.targetH) * scale)));
    const bool images = make_stereo_images(mirrorW, mirrorH);
    JobEnv eyes = window;
    eyes.targetW = stereoView->width;
    eyes.targetH = stereoView->height;
    stereoExposure = {};
    eyeDepthDrawn = false;
    depthWhy.clear();
    xrQuads.clear();  // before the eyes are planned: what is planned with them may add its own
    bool depth = images && stereoView->depth != render::EyeDepth::None;
    for (int i = 0; i < 2; ++i) {
        graph.set_resource_suffix(i == 0 ? "" : "~1");  // the second eye declares the same names
        postCams.clear();
        set_job_env(eyes);
        JobPlan plan;
        plan.name = "camera:" + std::to_string(i);
        plan.first = plan.last = true;
        plan.eye = i;
        plan.post = &stereoFrame->eyes[0];
        plan.shows = shows;
        frameShown = {};
        jobPrepass = {};
        plan_job(world, i == 0 ? left : right, plan);
        set_job_env(window);
        const CameraInfo& lens = stereoFrame->eyes[std::size_t(i)];
        depth = depth && plan_eye_depth(i, jobPrepass, lens.nearPlane, lens.farPlane);
        GraphPass copy;
        copy.name = "eye-copy:" + std::to_string(i);
        if (frameShown.valid()) copy.reads.push_back(frameShown);
        copy.sideEffect = true;
        copy.execute = [this, i, images](const PassContext&) {
            const bool linearPicture = gpu.linear() && !finalEncoded;
            Target* cover = see_through() ? seeThroughFx.coverage(i) : nullptr;
            if (images && cover && cover->color.id)
                seeThroughFx.compose(gpu, eyeImage[std::size_t(i)], final_view(), cover->texView, linearPicture);
            else if (images)
                blit_into(eyeImage[std::size_t(i)], final_view(), linearPicture, Vec4{}, "eye-copy");
            // The next eye starts from the scene's own target again.
            filterActive = hudActive = outActive = outFilterActive = screenActive = finalEncoded = false;
        };
        graph.add_pass(std::move(copy));
    }
    graph.set_resource_suffix("");
    eyeDepthDrawn = depth;

    // The screen-space items: made ready once, drawn over the window's picture and on the panel in front of each eye
    // (or into a picture of their own, a layer of the headset's runtime: renderer_xr_layers.cpp).
    hudJob = nullptr;
    panelDrawn = Renderer::PanelDrawn::None;
    panelWhy.clear();
    std::vector<ResourceId> reads;
    if (hudFrame) {
        JobEnv env = window;
        env.physW = mirrorW;
        env.physH = mirrorH;
        set_job_env(env);
        JobPlan plan;
        plan.name = "screen";
        plan.first = false;
        plan.last = false;
        plan.hudOnly = true;
        plan.post = &stereoFrame->eyes[0];
        for (const ViewRequest& rq : hudFrame->views) plan.shows.push_back(rq.key);
        plan_job(world, *hudFrame, plan);
        set_job_env(window);
        for (const std::uint64_t key : plan.shows)
            if (const auto it = jobImages.find(key); it != jobImages.end()) reads.push_back(it->second.shown);
        for (const std::uint64_t key : shows)
            if (const auto it = jobImages.find(key); it != jobImages.end()) reads.push_back(it->second.shown);
    }
    if (!images) return;

    // One eye, cropped to the window's shape.
    const double cover = std::max(double(mirrorW) / physW, double(mirrorH) / physH);
    const float w = float(mirrorW / (physW * cover)), h = float(mirrorH / (physH * cover));
    const Vec4 crop{0.5f * (1.0f - w), 0.5f * (1.0f - h), w, h};
    DrawContext* hud = hudJob;
    GraphPass mirror;
    mirror.name = "mirror";
    mirror.reads = reads;
    mirror.sideEffect = true;
    mirror.execute = [this, hud, crop](const PassContext&) {
        if (see_through()) {
            const render::SeeThrough& see = stereoView->seeThrough;
            TextureAsset* picture =
                see.realWorld == render::RealWorld::Picture ? assets->texture(see.picture) : nullptr;
            seeThroughFx.real(gpu, mirrorImage, eyeImage[0].texView, picture ? picture->view : assets->white()->view,
                              see, crop);
        } else {
            blit_into(mirrorImage, eyeImage[0].texView, false, crop, "mirror");
        }
        if (hud) hud_into(*hud, mirrorImage, nullptr, "mirror-hud");
        mirrorActive = true;
        finalEncoded = true;
    };
    graph.add_pass(std::move(mirror));
    // After the mirror, which draws the items flat.
    const HudFacts facts = hud ? hud_facts(*hud) : HudFacts{};
    if (hud && stereoView->hasPanel && facts.any && !(stereoView->panelLayer && plan_panel_layer(*hud, facts, reads))) {
        panelDrawn = Renderer::PanelDrawn::Eyes;
        const Mat4 shape = Mat4::scale(Vec3{1.0f, float(mirrorH) / float(mirrorW), 1.0f});
        std::array<Mat4, 2> panelClip{};
        for (int i = 0; i < 2; ++i) {
            const Mat4 toClip = stereoFrame->eyes[std::size_t(i)].viewProj * stereoView->panel * shape;
            panelClip[std::size_t(i)] = toClip;
            GraphPass panel;
            panel.name = "ui-panel:" + std::to_string(i);
            panel.reads = reads;
            panel.sideEffect = true;
            panel.execute = [this, hud, i, toClip](const PassContext&) {
                hud_into(*hud, eyeImage[std::size_t(i)], &toClip, "ui-panel");
            };
            graph.add_pass(std::move(panel));
        }
        // The items write no depth of their own: without theirs, a compositor that puts the room behind the pictures
        // by their depth would hide them, and one that moves a late picture would move them as what is behind.
        if (eyeDepthDrawn) plan_panel_depth(*hud, facts, panelClip, reads);
    }
    eyesDrawn = true;
    ++eyesSerial;
}

// ---- the copy of the eyes into a headset's images (xr_graphics.cpp) -------------------------------------------------

void Renderer::Impl::hand_to_runtime(gpu::Image image, gpu::NativeState state) {
    // The explicit backends track states: a runtime takes a colour image back as RENDER_TARGET /
    // COLOR_ATTACHMENT_OPTIMAL and a depth image as DEPTH_WRITE / DEPTH_STENCIL_ATTACHMENT_OPTIMAL.
    const gpu::Backend api = gpu.device().backend();
    if (api != gpu::Backend::D3d12 && api != gpu::Backend::Vulkan) return;
    const gpu::NativeUse use{image, {}, state};
    gpu::CommandList& list = gpu.commands();
    if (list.begin_native({&use, 1})) {
        if (Result<void> r = list.end_native(); !r) log(LogLevel::Warn, "xr", r.error().to_string());
    }
}

RendererDeviceAccess::EyePictures RendererDeviceAccess::eye_pictures(const Renderer& renderer) {
    EyePictures out;
    const Renderer::Impl* im = renderer.impl_.get();
    if (!im || !im->eyesDrawn || !im->stereoView) return out;
    // Without the dynamic resolution's part of the scale: a step of it does not remake the headset's images.
    const float scale = im->renderBaseScale > 0.0f ? im->renderBaseScale : 1.0f;
    const auto side = [scale](int px) { return std::max(1, static_cast<int>(std::lround(double(px) * scale))); };
    out.serial = im->eyesSerial;
    out.width = side(im->stereoView->width);
    out.height = side(im->stereoView->height);
    out.quads = im->xrQuads;
    out.depth = im->eyeDepthDrawn;
    out.nearZ = im->eyeDepthNear;
    out.farZ = im->eyeDepthFar;
    return out;
}

bool RendererDeviceAccess::copy_eye(Renderer& renderer, int eye, gpu::Image image, gpu::View dst,
                                    gpu::PixelFormat format, int width, int height) {
    Renderer::Impl* im = renderer.impl_.get();
    if (!im || !im->eyesDrawn || eye < 0 || eye > 1) return false;
    Target target;
    target.colorAtt = dst;
    target.w = width;
    target.h = height;
    target.format.color = format;
    // The eye's picture holds display values and `format` is an sRGB one: the same bytes end up in the image. Seeing
    // through, its colour is premultiplied and the decode is of the straight colour.
    const Target& picture = im->eyeImage[std::size_t(eye)];
    if (im->see_through())
        im->seeThroughFx.decode(im->gpu, target, picture.texView);
    else
        im->blit_into(target, picture.texView, false, Vec4{}, "eye-submit", true, false,
                      picture.w == width && picture.h == height);
    im->hand_to_runtime(image);
    return true;
}

void Renderer::present_layer(const xr::PageLayer& layer) {
    if (!initialized()) return;
    Impl& im = *impl_;
    if (!im.eyesDrawn || !im.gpu.is_gl() || layer.framebuffer == 0 || layer.width <= 0 || layer.height <= 0) return;
    gpu::Swapchain sc;
    sc.width = layer.width;
    sc.height = layer.height;
    sc.sampleCount = 1;
    sc.depthFormat = gpu::PixelFormat::None;  // the layer is asked for without depth
    sc.gl.framebuffer = layer.framebuffer;
    PassDesc pass = PassDesc::for_swapchain(sc, im.gpu.device().environment_defaults());
    pass.label = "xr-layer";
    pass.colorLoad = gpu::LoadAction::Clear;
    // Seeing through, the page composites the layer over the real world by its alpha.
    const bool see = im.see_through();
    pass.clearColor = {0, 0, 0, see ? 0.0f : 1.0f};
    pass.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& list = im.gpu.commands();
    list.begin_pass(pass);
    for (std::size_t eye = 0; eye < layer.eyes.size(); ++eye) {
        const xr::LayerViewport& port = layer.eyes[eye];
        if (port.width <= 0 || port.height <= 0) continue;
        list.set_viewport_f(float(port.x), float(port.y), float(port.width), float(port.height), false);
        list.set_pipeline(see ? im.gpu.blit_keep_pipeline(pass.format) : im.gpu.blit_pipeline(pass.format));
        gpu::Bindings b;
        b.vertexBuffers[0] = im.gpu.fullscreen_triangle();
        b.views[VIEW_blit_tex] = im.eyeImage[eye].texView;
        b.samplers[SMP_blit_smp] = im.gpu.sampler(SamplerKind::Linear);
        list.set_bindings(b);
        blit_blit_vs_params_t u{};
        u.flip[0] = 1.0f;  // GL, as present(): the image is stored bottom row first
        apply_uniforms(list, UB_blit_blit_vs_params, u);
        const blit_blit_fs_params_t fu{};  // a plain copy: the eye images hold display values
        apply_uniforms(list, UB_blit_blit_fs_params, fu);
        list.draw(0, 3, 1);
    }
    list.end_pass();
    if (im.desc.headless) {
        im.gpu.commit_frame();
        im.gpu.note_commit();
    }
}

void RendererDeviceAccess::commit(Renderer& renderer) {
    Renderer::Impl* im = renderer.impl_.get();
    if (!im || !im->gpu.has_device()) return;
    im->gpu.commit_frame();
    im->gpu.note_commit();
}

}  // namespace fa
