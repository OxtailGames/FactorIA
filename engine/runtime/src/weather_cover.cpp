#include "fa/runtime/weather_cover.h"

#include <cmath>
#include <limits>

#include "fa/scene/components.h"
#include "fa/scene/weather.h"

namespace fa {

void update_weather_cover(World& world, Physics& physics) {
    PrecipitationCover& cover = weather_store(world).precip.cover;
    if (!cover.active()) return;
    const World& cw = world;
    RaycastOptions ro;  // every layer, triggers ignored: a trigger volume is not a roof
    ro.maxHits = 8;
    const float none = std::numeric_limits<float>::quiet_NaN();
    for (int i = 0; i < kPrecipRaysPerStep; ++i) {
        int ix = 0, iz = 0;
        const Vec3 origin = cover.next_origin(ix, iz);
        float roof = none;
        const auto is_roof = [&](Entity e) {
            const RigidBody3D* rb = cw.get<RigidBody3D>(e);
            return !rb || rb->type == BodyType::Static;
        };
        if (auto hit = physics.raycast3d(world, origin, Vec3{0, 1, 0}, kPrecipHeight, ro)) {
            if (is_roof(hit->entity)) {
                roof = hit->point.y;
            } else {
                // Something that moves is in the way: look through it, to the first static collider above.
                for (const RaycastHit& h : physics.raycast3d_all(world, origin, Vec3{0, 1, 0}, kPrecipHeight, ro))
                    if (is_roof(h.entity)) {
                        roof = h.point.y;
                        break;
                    }
            }
        }
        cover.record(ix, iz, roof);
    }
}

}  // namespace fa
