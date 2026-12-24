// Private (snapshot prototype): the 2D physics of a Physics captured in memory and put back in place. 3D physics is not
// part of it.
#pragma once

#include <cstddef>
#include <memory>

#include "fa/physics/physics.h"
#include "physics_internal.h"

namespace fa {

struct PhysicsSnapshotAccess {
    using Image2D = detail::Physics2D::Image;
    static std::shared_ptr<Image2D> make_image();
    // Call both between steps. capture() reuses the image's memory, and from the first one on Physics2D makes its Box2D
    // calls in entity order where it walked a hash map (a restored map need not iterate as the first did).
    static void capture(Physics& physics, Image2D& out);
    // false (nothing changes) when there is no Box2D world to restore into, or it sits in another slot: after a scene
    // change, step once first. The World is the caller's: components and entities must be those of the capture.
    static bool restore(Physics& physics, const Image2D& image);
    static std::size_t box2d_bytes(const Image2D& image);
    static detail::Physics2D& backend2d(Physics& physics);  // physics.cpp
};

}  // namespace fa
