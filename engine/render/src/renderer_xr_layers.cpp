// What a headset's runtime composes besides the two eyes (docs/design/XR.md, "Layers"): the panel of the screen-space
// items as a picture of its own, and the depth of the eyes. xr_graphics.cpp hands the pictures to the runtime.
#include <algorithm>
#include <cmath>
#include <cstring>

#include "renderer_impl.h"

namespace fa {

using namespace render;

namespace {

constexpr int kMostPanelSide = 4096;
constexpr float kPanelCover = 0.02f;   // the panel's alpha from which its distance is the eye's depth there
constexpr std::size_t kMostQuads = 8;  // a runtime composes 16 layers at least (XrSystemProperties)

int side_of(double px) { return static_cast<int>(std::clamp(std::round(px), 1.0, double(kMostPanelSide))); }

}  // namespace

void Renderer::Impl::add_quad_layer(gpu::View source, int width, int height, const Mat4& place, float radius) {
    if (!stereoView || xrQuads.size() >= kMostQuads || width <= 0 || height <= 0) return;
    xrQuads.push_back({source, width, height, stereoView->tracking.inverse() * place, radius});
}

bool Renderer::Impl::make_panel_image(const HudFacts& facts) {
    // As many pixels across as the design size has at the render scale, or as the panel covers of an eye's picture if
    // that is more (the panel is 1.2 times as wide as it is far). The dynamic resolution's steps do not change it.
    const float base = renderBaseScale > 0.0f ? renderBaseScale : 1.0f;
    const StereoEye& eye = stereoView->eyes[0];
    const double span = double(std::tan(eye.right)) - double(std::tan(eye.left));
    const double seen = span > 0.0 ? double(stereoView->width) * double(base) * 1.2 / span : 0.0;
    const double designW = facts.width, designH = facts.height;
    const int width = side_of(std::max(designW * double(base), seen));
    const int height = side_of(double(width) * designH / designW);

    if (panelImage.color.id && panelImage.w == width && panelImage.h == height) return true;
    destroy_target(gpu.device(), panelImage);
    if (panelFailedW == width && panelFailedH == height) return false;
    TargetDesc d;
    d.label = "eye-panel";
    d.width = width;
    d.height = height;
    d.colorFormat = gpu::PixelFormat::Rgba8;
    d.depthFormat = kSceneDepthFormat;
    panelImage = make_target(gpu.device(), d);
    if (panelImage.valid(gpu.device())) return true;
    destroy_target(gpu.device(), panelImage);
    panelFailedW = width;
    panelFailedH = height;
    return false;
}

void Renderer::Impl::plan_panel_depth(DrawContext& hud, const HudFacts& facts, const std::array<Mat4, 2>& toClip,
                                      const std::vector<ResourceId>& reads) {
    if (!make_panel_image(facts)) return;
    DrawContext* ctx = &hud;
    GraphPass flat;
    flat.name = "ui-panel:flat";
    flat.reads = reads;
    flat.sideEffect = true;
    flat.execute = [this, ctx](const PassContext&) { hud_picture(*ctx, panelImage); };
    graph.add_pass(std::move(flat));
    for (int i = 0; i < 2; ++i) {
        GraphPass pass;
        pass.name = "ui-panel-depth:" + std::to_string(i);
        pass.sideEffect = true;
        pass.execute = [this, i, clip = toClip[std::size_t(i)]](const PassContext&) {
            const Target& to = eyeDepth[std::size_t(i)];
            PassDesc p = pass_into(to, "eye-panel-depth");
            p.colorLoad = gpu::LoadAction::Load;  // the scene's depth, around the panel
            p.colorStore = gpu::StoreAction::Store;
            gpu::CommandList& cl = gpu.commands();
            cl.begin_pass(p);
            cl.set_pipeline(gpu.xr_depth_panel_pipeline(to.format));
            gpu::Bindings b;
            b.vertexBuffers[0] = gpu.fullscreen_triangle();
            b.views[VIEW_xr_depth_panel_tex] = panelImage.texView;
            b.samplers[SMP_xr_depth_panel_smp] = gpu.sampler(SamplerKind::Linear);
            cl.set_bindings(b);
            xr_depth_xr_depth_panel_vs_params_t vu{};
            std::memcpy(vu.mvp, clip.m, sizeof vu.mvp);
            vu.rows[0] = gpu.is_gl() ? 1.0f : 0.0f;
            apply_uniforms(cl, UB_xr_depth_xr_depth_panel_vs_params, vu);
            xr_depth_xr_depth_panel_fs_params_t fu{};
            // The planes in world units, as the eye's own projection has them.
            const float metre = stereoView->unitsPerMetre > 0.0f ? stereoView->unitsPerMetre : 1.0f;
            fu.limits[0] = eyeDepthNear * metre;
            fu.limits[1] = eyeDepthFar * metre;
            fu.limits[2] = kPanelCover;
            apply_uniforms(cl, UB_xr_depth_xr_depth_panel_fs_params, fu);
            cl.draw(0, 3, 1);
            cl.end_pass();
        };
        graph.add_pass(std::move(pass));
    }
}

bool Renderer::Impl::plan_panel_layer(DrawContext& hud, const HudFacts& facts, const std::vector<ResourceId>& reads) {
    panelWhy = facts.readsBehind;
    if (!panelWhy.empty()) return false;
    if (!make_panel_image(facts)) {
        panelWhy = "the image of the panel could not be made (see the gpu lines of the log)";
        return false;
    }
    const int width = panelImage.w, height = panelImage.h;

    GraphPass pass;
    pass.name = "ui-panel:layer";
    pass.reads = reads;
    pass.sideEffect = true;
    DrawContext* ctx = &hud;
    pass.execute = [this, ctx](const PassContext&) { hud_picture(*ctx, panelImage); };
    graph.add_pass(std::move(pass));
    add_quad_layer(panelImage.texView, width, height,
                   stereoView->panel * Mat4::scale(Vec3{1.0f, float(height) / float(width), 1.0f}));
    panelDrawn = Renderer::PanelDrawn::Layer;
    return true;
}

bool Renderer::Impl::plan_eye_depth(int eye, ResourceId prepass, float nearP, float farP) {
    if (!prepass.valid()) {
        if (!stereoFrame || stereoView->depth != render::EyeDepth::IfThere)
            depthWhy = "the head camera draws no depth of the scene";
        else if (game_samples() > 1)
            depthWhy = "forward shading with MSAA keeps no depth that can be read: set the project's xr.depthLayer to "
                       "\"prepass\" (the opaque meshes drawn once more per eye)";
        else
            depthWhy = "no effect of the camera has the frame draw a depth: set the project's xr.depthLayer to "
                       "\"prepass\" (the opaque meshes drawn once more per eye, and two passes for the eyes)";
        return false;
    }
    Target& t = eyeDepth[std::size_t(eye)];
    if (!t.color.id || t.w != physW || t.h != physH) {
        destroy_target(gpu.device(), t);
        TargetDesc d;
        d.label = eye == 0 ? "eye-depth-left" : "eye-depth-right";
        d.width = physW;
        d.height = physH;
        d.colorFormat = gpu::PixelFormat::R32F;
        d.storage = gpu.device().features().compute;  // capture_eye_depth reads it back
        const bool failedBefore = eyeDepthFailedW == physW && eyeDepthFailedH == physH;
        if (!failedBefore) t = make_target(gpu.device(), d);
        if (failedBefore || !t.valid(gpu.device())) {
            destroy_target(gpu.device(), t);
            eyeDepthFailedW = physW;
            eyeDepthFailedH = physH;
            depthWhy = "the image of the depth could not be made (see the gpu lines of the log)";
            return false;
        }
    }
    const float metre = stereoView->unitsPerMetre > 0.0f ? stereoView->unitsPerMetre : 1.0f;
    eyeDepthNear = nearP / metre;
    eyeDepthFar = farP / metre;

    GraphPass pass;
    pass.name = "eye-depth:" + std::to_string(eye);
    pass.reads = {prepass};
    pass.sideEffect = true;
    pass.execute = [this, eye, prepass, nearP, farP](const PassContext& c) {
        const Target* from = transient_targets().get(c.handle(prepass));
        if (!from) return;
        const Target& to = eyeDepth[std::size_t(eye)];
        const gpu::Pipeline pipeline = gpu.xr_depth_convert_pipeline(to.format);
        PassDesc p = pass_into(to, "eye-depth");
        p.colorLoad = gpu::LoadAction::DontCare;
        p.colorStore = gpu::StoreAction::Store;
        draw_depth_copy(p, pipeline, from->texView, from->w, from->h, to.w, to.h, nearP, farP);
    };
    graph.add_pass(std::move(pass));
    return true;
}

void Renderer::Impl::draw_depth_copy(const PassDesc& pass, gpu::Pipeline pipeline, gpu::View from, int fromW, int fromH,
                                     int toW, int toH, float nearP, float farP) {
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pass);
    cl.set_pipeline(pipeline);
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_xr_depth_tex] = from;
    b.samplers[SMP_xr_depth_smp] = gpu.sampler(SamplerKind::Nearest);
    cl.set_bindings(b);
    xr_depth_xr_depth_params_t u{};
    u.planes[0] = nearP;
    u.planes[1] = farP;
    u.sizes[0] = static_cast<float>(fromW) / static_cast<float>(std::max(1, toW));
    u.sizes[1] = static_cast<float>(fromH) / static_cast<float>(std::max(1, toH));
    u.sizes[2] = static_cast<float>(fromW - 1);
    u.sizes[3] = static_cast<float>(fromH - 1);
    apply_uniforms(cl, UB_xr_depth_xr_depth_params, u);
    cl.draw(0, 3, 1);
    cl.end_pass();
}

bool RendererDeviceAccess::copy_depth(Renderer& renderer, int eye, gpu::Image image, gpu::View dst, int width,
                                      int height) {
    Renderer::Impl* im = renderer.impl_.get();
    if (!im || !im->eyesDrawn || !im->eyeDepthDrawn || eye < 0 || eye > 1) return false;
    const Target& from = im->eyeDepth[std::size_t(eye)];
    PassDesc p;
    p.label = "eye-depth-submit";
    p.depth = dst;
    p.format.color = gpu::PixelFormat::None;
    p.format.depth = gpu::PixelFormat::Depth;
    p.depthLoad = gpu::LoadAction::DontCare;
    p.depthStore = gpu::StoreAction::Store;
    im->draw_depth_copy(p, im->gpu.xr_depth_write_pipeline(), from.texView, from.w, from.h, width, height, 0.0f, 0.0f);
    im->hand_to_runtime(image, gpu::NativeState::DepthWrite);
    return true;
}

std::string Renderer::depth_why() const { return impl_ && impl_->stereoView ? impl_->depthWhy : std::string{}; }

bool Renderer::capture_eye_depth(int eye, std::vector<float>& out, int& width, int& height, std::string* error) {
    const auto fail = [error](const char* why) {
        if (error) *error = why;
        return false;
    };
    if (!initialized() || !impl_->eyeDepthDrawn || eye < 0 || eye > 1)
        return fail("there is no depth of the eyes: the last frame kept none (Renderer::depth_why)");
    Impl& im = *impl_;
    gpu::Device& device = im.gpu.device();
    if (!device.features().compute) return fail("this GPU cannot read a float image back (no compute)");
    if (!im.gpu.committed()) {  // as capture()
        im.gpu.commit_frame();
        im.gpu.note_commit();
    }
    const Target& t = im.eyeDepth[std::size_t(eye)];
    std::vector<std::uint8_t> bytes;
    if (!device.read_storage_image(t.color, gpu::PixelFormat::R32F, 0, 0, t.w, t.h, bytes).ok())
        return fail("the depth could not be read back");
    width = t.w;
    height = t.h;
    out.resize(static_cast<std::size_t>(t.w) * static_cast<std::size_t>(t.h));
    if (bytes.size() < out.size() * sizeof(float)) return fail("the depth read back short");
    std::memcpy(out.data(), bytes.data(), out.size() * sizeof(float));
    return true;
}

bool RendererDeviceAccess::copy_layer(Renderer& renderer, const XrQuad& quad, gpu::Image image, gpu::View dst,
                                      gpu::PixelFormat format, int width, int height) {
    Renderer::Impl* im = renderer.impl_.get();
    if (!im || !im->eyesDrawn) return false;
    Target target;
    target.colorAtt = dst;
    target.w = width;
    target.h = height;
    target.format.color = format;
    im->blit_into(target, quad.texture, false, Vec4{}, "layer-submit", true, true);
    im->hand_to_runtime(image);
    return true;
}

Renderer::PanelDrawn Renderer::panel_drawn() const {
    return impl_ && impl_->stereoView ? impl_->panelDrawn : PanelDrawn::None;
}

std::string Renderer::panel_why() const { return impl_ && impl_->stereoView ? impl_->panelWhy : std::string{}; }

}  // namespace fa
