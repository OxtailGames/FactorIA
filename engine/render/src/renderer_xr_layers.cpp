// The layers a headset's runtime composes besides the two eyes (docs/design/XR.md, "Layers"): the panel of the
// screen-space items as a picture of its own. xr_graphics.cpp hands the pictures to the runtime.
#include <algorithm>
#include <cmath>

#include "renderer_impl.h"

namespace fa {

using namespace render;

namespace {

constexpr int kMostPanelSide = 4096;
constexpr std::size_t kMostQuads = 8;  // a runtime composes 16 layers at least (XrSystemProperties)

int side_of(double px) { return static_cast<int>(std::clamp(std::round(px), 1.0, double(kMostPanelSide))); }

}  // namespace

void Renderer::Impl::add_quad_layer(gpu::View source, int width, int height, const Mat4& place, float radius) {
    if (!stereoView || xrQuads.size() >= kMostQuads || width <= 0 || height <= 0) return;
    xrQuads.push_back({source, width, height, stereoView->tracking.inverse() * place, radius});
}

bool Renderer::Impl::plan_panel_layer(DrawContext& hud, const HudFacts& facts, const std::vector<ResourceId>& reads) {
    panelWhy = facts.readsBehind;
    if (!panelWhy.empty()) return false;

    // As many pixels across as the design size has at the render scale, or as the panel covers of an eye's picture if
    // that is more (the panel is 1.2 times as wide as it is far). The dynamic resolution's steps do not change it.
    const float base = renderBaseScale > 0.0f ? renderBaseScale : 1.0f;
    const StereoEye& eye = stereoView->eyes[0];
    const double span = double(std::tan(eye.right)) - double(std::tan(eye.left));
    const double seen = span > 0.0 ? double(stereoView->width) * double(base) * 1.2 / span : 0.0;
    const double designW = facts.width, designH = facts.height;
    const int width = side_of(std::max(designW * double(base), seen));
    const int height = side_of(double(width) * designH / designW);

    if (!panelImage.color.id || panelImage.w != width || panelImage.h != height) {
        destroy_target(gpu.device(), panelImage);
        TargetDesc d;
        d.label = "eye-panel";
        d.width = width;
        d.height = height;
        d.colorFormat = gpu::PixelFormat::Rgba8;
        d.depthFormat = kSceneDepthFormat;
        panelImage = make_target(gpu.device(), d);
        if (!panelImage.valid(gpu.device())) {
            destroy_target(gpu.device(), panelImage);
            panelWhy = "the image of the panel could not be made (see the gpu lines of the log)";
            return false;
        }
    }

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
