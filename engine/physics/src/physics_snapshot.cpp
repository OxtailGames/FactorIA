// PhysicsSnapshotAccess (fa/physics/snapshot.h): the two back-ends one after the other (physics2d_snapshot.cpp and
// physics3d_snapshot.cpp).
#include <algorithm>

#include "physics_internal.h"
#include "state_hash.h"

namespace fa {

namespace detail {

struct Delete2DImage {
    void operator()(Physics2D::Image* image) const { Physics2D::delete_image(image); }
};
// (as physics.cpp frees the back-end: a build without 3D physics must not name anything of it)
struct Delete3DImage {
    void operator()(Physics3D::Image* image) const {
        if constexpr (physics3d_possible()) Physics3D::delete_image(image);
    }
};

struct PhysicsImageData {
    const Physics2D* owner = nullptr;  // the back-end of the captured Physics; null = empty image
    std::unique_ptr<Physics2D::Image, Delete2DImage> d2;
    std::unique_ptr<Physics3D::Image, Delete3DImage> d3;  // null without 3D physics
};

}  // namespace detail

PhysicsImage::PhysicsImage() = default;
PhysicsImage::~PhysicsImage() = default;
PhysicsImage::PhysicsImage(PhysicsImage&&) noexcept = default;
PhysicsImage& PhysicsImage::operator=(PhysicsImage&&) noexcept = default;

bool PhysicsImage::empty() const { return !data_ || !data_->owner; }

std::size_t PhysicsImage::bytes() const {
    if (empty()) return 0;
    std::size_t total = detail::Physics2D::image_bytes(*data_->d2);
    if constexpr (detail::physics3d_possible())
        if (data_->d3) total += detail::Physics3D::image_bytes(*data_->d3);
    return total;
}

void PhysicsSnapshotAccess::capture(Physics& physics, PhysicsImage& out) {
    if (!out.data_) out.data_ = std::make_unique<detail::PhysicsImageData>();
    detail::PhysicsImageData& data = *out.data_;
    detail::Physics2D& two = backend2d(physics);
    if (!data.d2) data.d2.reset(detail::Physics2D::make_image());
    two.capture(*data.d2);
    if constexpr (detail::physics3d_possible())
        if (const detail::Physics3D* three = backend3d(physics)) {
            if (!data.d3) data.d3.reset(detail::Physics3D::make_image());
            three->capture(*data.d3);
        }
    data.owner = &two;
}

Result<void> PhysicsSnapshotAccess::can_restore(Physics& physics, World& world, const PhysicsImage& image) {
    if (image.empty()) return make_error("physics restore: the image is empty", "capture into it before restoring it");
    const detail::PhysicsImageData& data = *image.data_;
    detail::Physics2D& two = backend2d(physics);
    if (data.owner != &two)
        return make_error("physics restore: the image was captured from another Physics",
                          "restore it into the Physics that captured it");
    const World* of2d = detail::Physics2D::image_world(*data.d2);
    const World* of3d = nullptr;
    if constexpr (detail::physics3d_possible())
        if (data.d3) of3d = detail::Physics3D::image_world(*data.d3);
    if ((of2d && of2d != &world) || (of3d && of3d != &world))
        return make_error(
            "physics restore: the image was captured while stepping another World, and stepping this one would build "
            "the physics again from nothing",
            "restore the entities and components of the captured World object first (not a copy of it), then the "
            "physics");
    return two.can_restore(*data.d2);
}

Result<void> PhysicsSnapshotAccess::restore(Physics& physics, World& world, const PhysicsImage& image) {
    if (auto r = can_restore(physics, world, image); !r) return r;
    const detail::PhysicsImageData& data = *image.data_;
    detail::Physics2D& two = backend2d(physics);
    // 2D first: it is the only one that can refuse.
    if (Result<void> done = two.restore(*data.d2); !done) return done;
    if constexpr (detail::physics3d_possible())
        if (detail::Physics3D* three = backend3d(physics); three && data.d3) three->restore(*data.d3);
    return {};
}

PhysicsStateHash PhysicsSnapshotAccess::hash(Physics& physics) {
    PhysicsStateHash result;
    detail::StateHasher hasher(result);
    backend2d(physics).hash_state(hasher);
    if constexpr (detail::physics3d_possible())
        if (const detail::Physics3D* three = backend3d(physics)) three->hash_state(hasher);
    hasher.finish();
    return result;
}

std::string PhysicsSnapshotAccess::first_difference(const PhysicsStateHash& expected, const PhysicsStateHash& actual) {
    const std::size_t n = std::min(expected.parts.size(), actual.parts.size());
    for (std::size_t i = 0; i < n; ++i) {
        const auto& [name, value] = expected.parts[i];
        const auto& [otherName, otherValue] = actual.parts[i];
        if (name != otherName) return "expected '" + name + "', found '" + otherName + "'";
        if (value != otherValue) return name;
    }
    if (expected.parts.size() > n) return "missing '" + expected.parts[n].first + "'";
    if (actual.parts.size() > n) return "extra '" + actual.parts[n].first + "'";
    return {};
}

}  // namespace fa
