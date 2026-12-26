// M126.1: the CPU side of the screen-space global illumination: the settings a stack gives (ssgi_from_stack), what it asks of the frame
// (make_post_plan) and what a graphics preset leaves of it.
#include "test_util.h"

#include <memory>

#include "fa/render/graphics_preset.h"
#include "fa/scene/postprocess.h"
#include "postprocess.h"
#include "quality.h"
#include "render_internal.h"

using namespace fa;
using namespace fa::render;
using namespace fa::test;

namespace {

PostStack stack_of(const PostProcess& p) {
    PostStack s;
    s.fx = p;
    if (p.ssgiEnabled) s.mask |= std::uint32_t(1) << int(PostEffect::Ssgi);
    return s;
}

}  // namespace

TEST_CASE("ssgi: the settings of a stack are clamped, and nothing to add is off") {
    PostProcess p;
    CHECK_FALSE(render::ssgi_from_stack(stack_of(p)).enabled);
    p.ssgiEnabled = true;
    render::SsgiSettings s = render::ssgi_from_stack(stack_of(p));
    CHECK(s.enabled);
    CHECK(s.quality == 1);
    CHECK(s.intensity == 1.0f);
    CHECK(s.radius == 2.0f);
    CHECK(s.thickness == 0.5f);
    p.ssgiIntensity = 100.0f;
    p.ssgiRadius = 1.0e9f;
    p.ssgiThickness = -3.0f;
    p.ssgiQuality = SsgiQuality::Ultra;
    s = render::ssgi_from_stack(stack_of(p));
    CHECK(s.quality == 3);
    CHECK(s.intensity == 4.0f);
    CHECK(s.radius == 50.0f);
    CHECK(s.thickness == 0.01f);
    p.ssgiIntensity = 0.0f;
    CHECK_FALSE(render::ssgi_from_stack(stack_of(p)).enabled);
    p.ssgiIntensity = 1.0f;
    p.ssgiRadius = 0.0f;
    CHECK_FALSE(render::ssgi_from_stack(stack_of(p)).enabled);
}

TEST_CASE("ssgi: only a camera that runs it asks for the prepass, the velocity and the G-buffer") {
    CameraInfo cam;
    cam.perspective = true;
    PostProcess fx;
    fx.ssgiEnabled = true;
    cam.postStack = std::make_shared<PostStack>(stack_of(fx));
    render::PostPlan plan = render::make_post_plan(cam, false);
    CHECK(plan.ssgi.enabled);
    CHECK(plan.needsDepth);
    CHECK(plan.needsNormals);
    CHECK(plan.needsGbuffer);
    CHECK(plan.needsVelocity);

    fx.ssgiIntensity = 0.0f;
    cam.postStack = std::make_shared<PostStack>(stack_of(fx));
    plan = render::make_post_plan(cam, false);
    CHECK_FALSE(plan.ssgi.enabled);
    CHECK_FALSE(plan.needsDepth);
    CHECK_FALSE(plan.needsGbuffer);
    CHECK_FALSE(plan.needsVelocity);
}

TEST_CASE("ssgi: graphics presets turn it off on low and cap its quality") {
    PostProcess p;
    p.ssgiEnabled = true;
    p.ssgiQuality = SsgiQuality::Ultra;
    const PostStack full = stack_of(p);
    PostStack low = full;
    apply_quality_limits(low, graphics_preset_table(GraphicsPreset::Low).limits);
    CHECK_FALSE(low.has(PostEffect::Ssgi));
    PostStack medium = full;
    apply_quality_limits(medium, graphics_preset_table(GraphicsPreset::Medium).limits);
    CHECK(medium.has(PostEffect::Ssgi));
    CHECK(medium.fx.ssgiQuality == SsgiQuality::Low);
    PostStack high = full;
    apply_quality_limits(high, graphics_preset_table(GraphicsPreset::High).limits);
    CHECK(high.fx.ssgiQuality == SsgiQuality::High);
    PostStack ultra = full;
    apply_quality_limits(ultra, graphics_preset_table(GraphicsPreset::Ultra).limits);
    CHECK(ultra.fx.ssgiQuality == SsgiQuality::Ultra);
}
