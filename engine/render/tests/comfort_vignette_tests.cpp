#include <doctest/doctest.h>

#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_interaction.h"
#include "renderer_comfort.h"

using namespace fa;

TEST_CASE("xr comfort: the vignette is added to the cameras of a moving player only") {
    World world;
    const Entity player = world.create("player");
    const Entity head = world.create("head");
    const Entity other = world.create("minimap");
    world.set_parent(head, player);
    XRLocomotion mover;
    world.add<XRLocomotion>(player, mover);

    std::shared_ptr<const render::PostStack> stack;
    apply_comfort_vignette(world, head, stack, Vec2{0.5f, 0.5f});
    CHECK_FALSE(stack);  // standing: nothing, not even a stack

    world.get<XRLocomotion>(player)->vignetteNow = 0.5f;
    apply_comfort_vignette(world, other, stack, Vec2{0.5f, 0.5f});
    CHECK_FALSE(stack);
    apply_comfort_vignette(world, head, stack, Vec2{0.4f, 0.6f});
    REQUIRE(stack);
    CHECK(stack->has(PostEffect::Vignette));
    CHECK(stack->effect_count() == 1);
    CHECK(stack->fx.vignetteIntensity == doctest::Approx(0.8f));
    CHECK(stack->fx.vignetteSmoothness == doctest::Approx(0.75f));
    CHECK(stack->fx.vignetteCenter.x == doctest::Approx(0.4f));

    // A camera's own darker vignette stays, and the stack that came in is not written to.
    auto own = std::make_shared<render::PostStack>();
    own->mask = 1u << int(PostEffect::Vignette);
    own->fx.vignetteIntensity = 1.0f;
    std::shared_ptr<const render::PostStack> shared = own;
    apply_comfort_vignette(world, head, shared, Vec2{0.5f, 0.5f});
    CHECK(shared != own);
    CHECK(shared->fx.vignetteIntensity == 1.0f);
    CHECK(own->fx.vignetteSmoothness != doctest::Approx(0.75f));
}
