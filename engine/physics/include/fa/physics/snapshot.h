// The physics, 2D and 3D, kept in memory and put back: stepping after a restore gives what stepping gave after the
// capture, bit for bit, contacts, joints, sleep and events included. An engine-internal API (rolling a game back to an
// earlier step), not a command.
//
// An image belongs to the process, the Physics and the World it was taken from. It does not hold the World: restore the
// entities and their components first, then the physics. Both calls go between two steps, never from a physics callback.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/types.h"
#include "fa/physics/physics.h"

namespace fa {

namespace detail {
class Physics2D;
class Physics3D;
struct PhysicsImageData;
}  // namespace detail

// One captured state. Its buffers are kept for the next capture: in a scene that has stopped growing, capturing and
// restoring reuse them. A restore takes new memory for what was removed since the capture (a broken joint's entry, the
// entry of a destroyed body); with libc++ there is nothing else, other standard libraries may also allocate inside a
// container copy.
class PhysicsImage {
public:
    PhysicsImage();
    ~PhysicsImage();
    PhysicsImage(PhysicsImage&&) noexcept;
    PhysicsImage& operator=(PhysicsImage&&) noexcept;

    bool empty() const;         // nothing was captured into it
    std::size_t bytes() const;  // the memory its captured state takes, approximately

private:
    friend struct PhysicsSnapshotAccess;
    std::unique_ptr<detail::PhysicsImageData> data_;
};

// A hash of everything the physics carries from one step to the next, in named parts ("3d body box3 (entity 7) velocity").
struct PhysicsStateHash {
    std::uint64_t total = 0;
    std::vector<std::pair<std::string, std::uint64_t>> parts;
};

struct PhysicsSnapshotAccess {
    // Writes the state of `physics` into `out`, replacing what it held.
    static void capture(Physics& physics, PhysicsImage& out);
    // Puts the captured state back into `physics`, which steps `world`. An error changes nothing and says why: an empty
    // image, another Physics or World than the capture's, or a 2D world that now sits in another slot.
    static Result<void> restore(Physics& physics, World& world, const PhysicsImage& image);
    // What restore() would refuse, without touching anything (`world` is the object restore() would be given).
    static Result<void> can_restore(Physics& physics, World& world, const PhysicsImage& image);
    // For tests and desync reports: equal states give equal hashes, in the same process or another.
    static PhysicsStateHash hash(Physics& physics);
    // "" when the two hashes are equal, else the name of the first part that differs.
    static std::string first_difference(const PhysicsStateHash& expected, const PhysicsStateHash& actual);

    static detail::Physics2D& backend2d(Physics& physics);  // physics.cpp
    static detail::Physics3D* backend3d(Physics& physics);  // physics.cpp; null without 3D physics
};

}  // namespace fa
