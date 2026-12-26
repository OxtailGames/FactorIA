#include "renderer_comfort.h"

#include <algorithm>
#include <utility>

#include "fa/scene/xr_interaction.h"

namespace fa {

void apply_comfort_vignette(World& world, Entity camera, std::shared_ptr<const render::PostStack>& stack, Vec2 center) {
    const XRLocomotion* mover = nullptr;
    for (Entity e = camera; e && !mover; e = world.parent(e)) mover = std::as_const(world).get<XRLocomotion>(e);
    if (!mover || !(mover->vignetteNow > 0.0f)) return;
    const float amount = std::min(mover->vignetteNow, 1.0f);
    auto next = stack ? std::make_shared<render::PostStack>(*stack) : std::make_shared<render::PostStack>();
    PostProcess& f = next->fx;
    const bool own = next->has(PostEffect::Vignette);  // the camera's own stays where it is darker
    f.vignetteIntensity = std::max(std::min(amount * 1.6f, 1.0f), own ? f.vignetteIntensity : 0.0f);
    f.vignetteSmoothness = 0.5f + 0.5f * amount;
    f.vignetteRoundness = 1.0f;
    f.vignetteCenter = center;
    f.vignetteColor = Color{0.0f, 0.0f, 0.0f, 1.0f};
    f.vignetteEnabled = true;
    next->mask |= 1u << int(PostEffect::Vignette);
    stack = std::move(next);
}

}  // namespace fa
