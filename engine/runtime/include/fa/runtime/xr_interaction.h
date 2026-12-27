// The interaction kit's step (docs/XR_INTERACTION.md): works XRLocomotion, XRGrabber, XRSocket and XRMechanism once per
// fixed step, before the physics step, from the recorded input only. All its state is in those components.
#pragma once

#include <array>
#include <functional>

#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

class Input;
class Physics;
class World;

// Who may move a thing in a networked game: a grab asks first. The engine's own answer is "mine"; a session that
// shares entities between machines puts its own here (Engine::set_xr_ownership).
class XrOwnership {
public:
    // Asked: the answer is not here yet. The grabber keeps the thing (and shows it held) but does not move it, and asks
    // again every step. Refused: the grabber lets go.
    enum class Answer { Mine, Asked, Refused };
    virtual ~XrOwnership() = default;
    virtual Answer request(World& world, Entity thing) = 0;
    // Asked at every step for a thing a grabber has in its hand. True: it is another player's now, and the grabber
    // lets go where it is, without a throw.
    virtual bool lost(World& /*world*/, Entity /*thing*/) { return false; }
};

struct XrInteractionContext {
    World& world;
    Input& input;
    Physics& physics;
    float dt = 0.0f;
    XrOwnership* ownership = nullptr;
    // The ray of the mouse through the camera; false without one. May be empty.
    std::function<bool(Vec3& origin, Vec3& dir)> mouseRay;
    // Puts the XRTracked and XRHand entities where the hands are again, after the origin moved. May be empty.
    std::function<void()> replaceTracked;
    // Left and right: the stick is scrolling a list of the UI in the world, so it does not move or turn the player.
    std::array<bool, 2> stickTaken{};
};

// One fixed step. Nothing to do, at no cost, in a world with none of the kit's components.
void xr_interaction_step(XrInteractionContext& context);

}  // namespace fa
